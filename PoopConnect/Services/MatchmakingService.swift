import FirebaseFirestore

final class MatchmakingService {
    private let db = Firestore.firestore()
    private var sessionListeners: [ListenerRegistration] = []

    func joinQueue(uid: String, completion: @escaping (Result<Void, Error>) -> Void) {
        db.collection("waitingPool").document(uid).setData([
            "uid": uid,
            "joinedAt": FieldValue.serverTimestamp()
        ]) { error in
            if let error = error {
                completion(.failure(error))
            } else {
                completion(.success(()))
                self.tryPair(uid: uid)
            }
        }
    }

    func leaveQueue(uid: String) {
        db.collection("waitingPool").document(uid).delete()
    }

    /// Looks for another waiting user and, if found, pairs them atomically.
    /// Client-only matchmaking: good enough for v1 traffic levels, no Cloud Function required.
    private func tryPair(uid: String) {
        db.collection("waitingPool")
            .order(by: "joinedAt")
            .limit(to: 5)
            .getDocuments { snapshot, _ in
                guard let docs = snapshot?.documents else { return }
                guard let partner = docs.first(where: { $0.documentID != uid }) else { return }
                self.pair(uid, with: partner.documentID)
            }
    }

    private func pair(_ uidA: String, with uidB: String) {
        let waitingRefA = db.collection("waitingPool").document(uidA)
        let waitingRefB = db.collection("waitingPool").document(uidB)
        let sessionRef = db.collection("sessions").document()

        db.runTransaction({ transaction, errorPointer in
            let snapA: DocumentSnapshot
            let snapB: DocumentSnapshot
            do {
                snapA = try transaction.getDocument(waitingRefA)
                snapB = try transaction.getDocument(waitingRefB)
            } catch {
                errorPointer?.pointee = error as NSError
                return nil
            }
            // If either side already got claimed by a concurrent pairing, bail out.
            guard snapA.exists, snapB.exists else { return nil }

            transaction.deleteDocument(waitingRefA)
            transaction.deleteDocument(waitingRefB)
            transaction.setData([
                "userA": uidA,
                "userB": uidB,
                "status": "active",
                "createdAt": FieldValue.serverTimestamp()
            ], forDocument: sessionRef)
            return nil
        }) { _, error in
            if let error = error {
                print("Pairing transaction failed: \(error)")
            }
        }
    }

    /// Two separate queries, each equality-scoped to `uid`, rather than one query over
    /// every active session — Firestore rejects list queries it can't statically prove
    /// satisfy the security rules, and a query with no `uid` filter can't be proven safe.
    func listenForSession(uid: String, onMatched: @escaping (Session) -> Void) {
        func handle(_ snapshot: QuerySnapshot?) {
            guard let doc = snapshot?.documents.first else { return }
            let data = doc.data()
            guard let userA = data["userA"] as? String,
                  let userB = data["userB"] as? String else { return }
            onMatched(Session(
                id: doc.documentID,
                userA: userA,
                userB: userB,
                status: .active,
                createdAt: (data["createdAt"] as? Timestamp)?.dateValue() ?? Date()
            ))
        }

        let listenerA = db.collection("sessions")
            .whereField("userA", isEqualTo: uid)
            .whereField("status", isEqualTo: "active")
            .addSnapshotListener { snapshot, _ in handle(snapshot) }

        let listenerB = db.collection("sessions")
            .whereField("userB", isEqualTo: uid)
            .whereField("status", isEqualTo: "active")
            .addSnapshotListener { snapshot, _ in handle(snapshot) }

        sessionListeners = [listenerA, listenerB]
    }

    func stopListening() {
        sessionListeners.forEach { $0.remove() }
        sessionListeners = []
    }
}
