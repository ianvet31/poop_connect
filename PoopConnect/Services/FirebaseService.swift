import FirebaseAuth
import FirebaseFirestore
import FirebaseStorage
import UIKit

final class FirebaseService {
    static let shared = FirebaseService()

    let db = Firestore.firestore()
    private let storage = Storage.storage()

    private init() {}

    var currentUID: String? {
        Auth.auth().currentUser?.uid
    }

    func signInAnonymouslyIfNeeded(completion: @escaping (Result<String, Error>) -> Void) {
        if let uid = currentUID {
            completion(.success(uid))
            return
        }
        Auth.auth().signInAnonymously { result, error in
            if let error = error {
                completion(.failure(error))
                return
            }
            guard let uid = result?.user.uid else {
                completion(.failure(URLError(.unknown)))
                return
            }
            completion(.success(uid))
        }
    }

    func uploadDrawing(_ image: UIImage, sessionId: String, messageId: String, completion: @escaping (Result<URL, Error>) -> Void) {
        guard let data = image.pngData() else {
            completion(.failure(URLError(.cannotCreateFile)))
            return
        }
        let ref = storage.reference().child("sessions/\(sessionId)/\(messageId).png")
        let metadata = StorageMetadata()
        metadata.contentType = "image/png"
        ref.putData(data, metadata: metadata) { _, error in
            if let error = error {
                completion(.failure(error))
                return
            }
            ref.downloadURL { url, error in
                if let url = url {
                    completion(.success(url))
                } else {
                    completion(.failure(error ?? URLError(.unknown)))
                }
            }
        }
    }
}
