# Ghana Market Flutter Prototype

A Flutter social-commerce prototype for Ghanaian consumers, inspired by Alibaba-style marketplace breadth and short-form product discovery.

## Included flows

- For You product video feed
- Following seller video feed
- Riverpod authentication flow with sign in and sign up screens
- Firebase-backed auth service and Firestore profile bootstrap
- Supabase bootstrap service for future storage/realtime features
- Supabase-backed verified product discovery feed
- Product-linked upload flow for image/video posts
- Escrow checkout module with buyer protection states
- Buyer-seller chat
- Editable shopper profile
- Settings page with backend status and sign out
- Product detail sheet with standard pricing and delivery notes
- Feature-based project structure under `lib/core`, `lib/features`, and `lib/routes`

## Current structure

```text
lib/
├── core/
│   ├── constants/
│   ├── services/
│   ├── theme/
│   ├── utils/
│   └── widgets/
├── features/
│   ├── auth/
│   │   ├── controllers/
│   │   ├── models/
│   │   ├── screens/
│   │   ├── services/
│   │   └── widgets/
│   ├── home/
│   ├── profile/
│   └── settings/
├── routes/
├── app.dart
└── main.dart
```

## Run

```bash
cd ghana_market_flutter
flutter pub get
flutter run
```

## Backend setup

1. Create a Firebase project.
2. Run `flutterfire configure` in this project.
3. Enable Firebase Authentication with email/password.
4. Create a Firestore database for user profile documents.
5. Optional: pass Supabase config with `--dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...`.

If sign up returns `configuration_not_found`, open Firebase Console, select the `ghanamarketapp` project, go to Authentication > Sign-in method, and enable Email/Password. Then stop and rebuild the Flutter app.

## Feed backend setup

Run the Supabase feed schema in [supabase/feed_schema.sql](supabase/feed_schema.sql). It creates product-linked feed posts, like/save/report tables, ranking indexes, and storage policies for the `feed-media` bucket.

## Recommended next features

- Mobile money escrow provider integration
- Seller verification and ratings
- In-app dispute resolution
- Wishlist collections and referral rewards
- Logistics tracking for Accra, Kumasi, Takoradi, Tamale, and regional delivery
- Multi-language support for English, Twi, Ga, Ewe, and Hausa
