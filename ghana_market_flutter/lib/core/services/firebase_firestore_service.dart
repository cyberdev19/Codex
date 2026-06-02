import 'package:cloud_firestore/cloud_firestore.dart';

import 'backend_bootstrap.dart';

class FirebaseFirestoreService {
  FirebaseFirestoreService();

  FirebaseFirestore get _db => FirebaseFirestore.instance;

  Future<void> upsertUserProfile({
    required String uid,
    required Map<String, Object?> data,
  }) async {
    if (!BackendBootstrap.firebaseReady) {
      throw StateError('Firebase is not configured yet.');
    }

    // User profiles live in a predictable collection so marketplace features
    // can later join auth identity with delivery, verification, and settings.
    await _db.collection('users').doc(uid).set(
      {
        ...data,
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }
}
