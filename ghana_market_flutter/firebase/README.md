# Firebase Backend

This folder starts the backend contract for Makola Live.

## First Firebase services

- Firebase Authentication: email/password customer accounts.
- Cloud Firestore: user profiles, products, chats, and escrow order records.
- Cloud Storage for Firebase: user-uploaded feed images and videos.
- Firebase Security Rules: early access rules in `firestore.rules` and
  `storage.rules`.

## Setup

```bash
flutterfire configure
firebase login
firebase deploy --only firestore:rules,storage
```

If the Firebase CLI is not installed:

```bash
npm install -g firebase-tools
```

This repo is configured for the Firebase project `ghanamarketapp` through
`.firebaserc` and `firebase.json`.

## Initial collections

- `users/{uid}`: private customer profile, delivery area, role, and preferences.
- `products/{productId}`: seller product listings created by authenticated users.
- `feed_posts/{postId}`: public product-media posts shown in the vertical feed.
- `feed_post_reports/{reportId}`: buyer reports for moderation review.
- `chats/{chatId}`: buyer-seller conversation metadata.
- `orders/{orderId}`: escrow order records. Money movement should be handled by a trusted server function or payment provider webhook, never by direct client writes.

## Storage paths

- `feed-media/{uid}/{fileName}`: public read, owner write, image/video uploads
  under 50 MB.

## Supabase role

Supabase is still bootstrapped as an optional fallback for experiments, but
Firebase is now the primary backend for auth, product listings, feed posts, feed
media, and transactional marketplace data.
