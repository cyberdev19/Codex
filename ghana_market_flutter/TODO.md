# Ghana Market Flutter TODOs

## Authentication and Firebase

- Add the debug SHA-1 and SHA-256 certificate fingerprints in Firebase Console.
- Replace `android/app/google-services.json` after Firebase regenerates it with OAuth clients.
- Enable Firebase Authentication providers: Email/Password, Google, and Phone.
- Test email sign in, email sign up, Google sign in, and phone SMS sign in on a real Android device.
- Add Firebase web/iOS/macOS configuration files if those platforms need auth support.
- Add friendly retry and resend states for phone verification failures.
- Decide whether phone sign-up should require a name before sending the SMS code.
- Add auth integration tests with Firebase emulators or mocked auth services.

## Android Setup

- Replace the default Android `applicationId` and namespace before release.
- Update Firebase Android app registration after the final package name is chosen.
- Add release signing config and register the release SHA fingerprints in Firebase.
- Remove template TODO comments from Gradle files once package name, signing, and Firebase dependencies are finalized.
- Investigate the local Gradle signing report failure that prints `26.0.1`.

## Backend and Data

- Review Firestore security rules before exposing real user data.
- Add validation for marketplace user profile fields written after auth.
- Confirm whether Supabase is still needed alongside Firebase, then document which backend owns each feature.
- Add seed/dev data strategy for products, chats, checkout, and profiles.
- Add backend error logging that preserves details for developers while showing safe messages to users.

## Marketplace Features

- Finish product feed data loading from the chosen backend.
- Add product upload validation for title, price, media, location, and seller identity.
- Connect chat threads to real authenticated users.
- Connect checkout and escrow flows to a real payment/provider design.
- Add seller profile verification and buyer trust signals.
- Add empty, loading, and failure states for feed, chat, checkout, and profile pages.

## App Quality

- Add widget tests for sign-in, sign-up, phone auth UI, and auth error banners.
- Add controller/service tests for auth state transitions.
- Run `flutter analyze` and `flutter test` after each auth/backend change.
- Add responsive checks for smaller Android screens.
- Review copy for Ghana-first phone number examples and marketplace language.
- Add app icons, splash screen, and release metadata before distribution.

## Developer Workflow

- Fix the Codex/Windows command sandbox issue or restart the session when commands hang before execution.
- Document Firebase setup steps in `README.md`.
- Keep generated platform plugin files committed only when dependency changes require them.
- Separate unrelated worktree changes before committing auth-specific work.
