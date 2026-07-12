# Poop Connect

Dark-mode, toilet-themed iOS app that pairs two anonymous users 1-on-1 to chat (text + drawings) while they poop. The session ends and everything is cleared as soon as either person leaves.

## What's here

All Swift source is written by hand under `PoopConnect/`; there's no `.xcodeproj` committed because it's generated from `project.yml` via [XcodeGen](https://github.com/yonaskolb/XcodeGen). This keeps the repo diff-friendly and avoids hand-editing `project.pbxproj`.

```
PoopConnect/
  App/PoopConnectApp.swift        Firebase init, root scene
  Models/                         Session, Message
  Services/                       FirebaseService (auth/storage), MatchmakingService (pairing)
  ViewModels/                     MatchmakingViewModel, ChatViewModel
  Views/                          HomeView, WaitingView, ChatView, DrawingCanvasView, MessageBubble
  Theme/Theme.swift                Colors + button style
```

## One-time setup

1. **Install full Xcode** from the App Store (this machine only has the Command Line Tools, which can't build iOS apps). After installing, run:
   ```
   sudo xcode-select -s /Applications/Xcode.app/Contents/Developer
   ```

2. **Install XcodeGen**:
   ```
   brew install xcodegen
   ```

3. **Create a Firebase project** at [console.firebase.google.com](https://console.firebase.google.com):
   - Add an iOS app with bundle ID `com.poopconnect.app` (must match `project.yml`).
   - Download the generated `GoogleService-Info.plist` and place it at `PoopConnect/GoogleService-Info.plist` (already gitignored — it contains project keys).
   - Enable **Authentication → Sign-in method → Anonymous**.
   - Enable **Firestore Database** (start in production mode — rules are provided below).
   - Enable **Storage**.
   - Deploy the rules in this repo:
     ```
     firebase deploy --only firestore:rules,storage:rules
     ```
     (requires `firebase-tools`: `npm install -g firebase-tools`, then `firebase login` and `firebase use --add` to link this project)

4. **Generate the Xcode project and open it**:
   ```
   xcodegen generate
   open PoopConnect.xcodeproj
   ```
   Xcode will resolve the Firebase Swift Package on first build (`firebase-ios-sdk`).

5. Build & run on a simulator or device.

## Known v1 shortcuts (worth revisiting)

- **Matchmaking is client-only** (no Cloud Function): a transaction pairs the two oldest waiters. Fine for light traffic; a Cloud Function would be sturdier at scale and remove the client's ability to read the whole waiting pool.
- **No cleanup job**: ended sessions' Firestore docs and Storage images aren't auto-deleted. Add a scheduled Cloud Function to purge `sessions` where `status == "ended"` and their images after some delay.
- **No abandonment timeout**: if a user force-quits without tapping "Done," the other person's chat just goes quiet — there's no presence/heartbeat to detect that and auto-end the session.
- **No moderation/reporting**: anonymous 1-on-1 chat with drawing has obvious abuse potential; consider a report/block affordance before any real release.
