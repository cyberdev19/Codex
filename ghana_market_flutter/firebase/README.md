# Firebase Backend

This folder starts the backend contract for Makola Live.

## First Firebase services

- Firebase Authentication: email/password customer accounts.
- Cloud Firestore: user profiles, products, chats, and escrow order records.
- Firebase Security Rules: early access rules in `firestore.rules`.

## Setup

```bash
flutterfire configure
firebase deploy --only firestore:rules
```

## Initial collections

- `users/{uid}`: private customer profile, delivery area, role, and preferences.
- `products/{productId}`: seller product listings and video metadata.
- `chats/{chatId}`: buyer-seller conversation metadata.
- `orders/{orderId}`: escrow order records. Money movement should be handled by a trusted server function or payment provider webhook, never by direct client writes.

## Supabase role

Supabase is bootstrapped in the app for future use, most likely product video storage, realtime seller presence, or analytics experiments. Firebase remains the primary backend for auth and transactional marketplace data.
