import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/services/backend_bootstrap.dart';
import '../models/profile_model.dart';

class ProfileService {
  ProfileService();

  FirebaseFirestore get _db => FirebaseFirestore.instance;

  Future<ShopperProfile> fetchProfile({
    required String uid,
    String? email,
    String? displayName,
  }) async {
    if (!BackendBootstrap.firebaseReady) {
      throw StateError('Firebase is not configured yet.');
    }

    final doc = await _db.collection('users').doc(uid).get();
    if (doc.exists) {
      return ShopperProfile.fromFirestore(doc);
    }

    return ShopperProfile(
      uid: uid,
      displayName: _fallbackText(displayName, 'Marketplace user'),
      email: _fallbackText(email, ''),
      location: 'Ghana',
      phoneNumber: '',
      role: 'customer',
      updatedAt: null,
    );
  }

  Future<ShopperProfile> saveProfile(ShopperProfile profile) async {
    if (!BackendBootstrap.firebaseReady) {
      throw StateError('Firebase is not configured yet.');
    }

    await _db.collection('users').doc(profile.uid).set(
      {
        'displayName': profile.displayName.trim(),
        'email': profile.email.trim(),
        'location': profile.location.trim(),
        'phoneNumber': profile.phoneNumber.trim(),
        'role': profile.role.trim().isEmpty ? 'customer' : profile.role.trim(),
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );

    final saved = await _db.collection('users').doc(profile.uid).get();
    return ShopperProfile.fromFirestore(saved);
  }

  String _fallbackText(String? value, String fallback) {
    final trimmed = value?.trim() ?? '';
    return trimmed.isEmpty ? fallback : trimmed;
  }
}
