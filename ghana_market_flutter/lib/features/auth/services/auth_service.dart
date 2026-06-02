import 'package:firebase_auth/firebase_auth.dart';

import '../../../core/services/backend_bootstrap.dart';
import '../../../core/services/firebase_firestore_service.dart';
import '../models/app_user.dart';

class AuthService {
  AuthService({
    FirebaseAuth? firebaseAuth,
    FirebaseFirestoreService? firestoreService,
  })  : _firebaseAuth = firebaseAuth,
        _firestoreService = firestoreService ?? FirebaseFirestoreService();

  final FirebaseAuth? _firebaseAuth;
  final FirebaseFirestoreService _firestoreService;

  FirebaseAuth get _auth {
    if (!BackendBootstrap.firebaseReady) {
      throw StateError(
        'Firebase is not configured. Run flutterfire configure and add the platform config files.',
      );
    }

    return _firebaseAuth ?? FirebaseAuth.instance;
  }

  Stream<AppUser?> authStateChanges() {
    if (!BackendBootstrap.firebaseReady) {
      // The UI can still render locally while the backend is being connected.
      return Stream<AppUser?>.value(null);
    }

    return _auth.authStateChanges().map((user) {
      return user == null ? null : AppUser.fromFirebase(user);
    });
  }

  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
    } on FirebaseAuthException catch (error) {
      throw AuthException(_readableFirebaseMessage(error));
    }
  }

  Future<void> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      final user = credential.user;
      if (user == null) {
        throw const AuthException('Account creation failed. Try again.');
      }

      await user.updateDisplayName(name.trim());

      // Firebase Auth stores identity; Firestore stores marketplace profile
      // fields that will grow over time with delivery and seller preferences.
      await _firestoreService.upsertUserProfile(
        uid: user.uid,
        data: {
          'displayName': name.trim(),
          'email': email.trim(),
          'role': 'customer',
        },
      );
    } on FirebaseAuthException catch (error) {
      throw AuthException(_readableFirebaseMessage(error));
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }

  String _readableFirebaseMessage(FirebaseAuthException error) {
    return switch (error.code) {
      'email-already-in-use' => 'An account already exists for this email.',
      'invalid-email' => 'Enter a valid email address.',
      'user-not-found' => 'No account exists for this email.',
      'wrong-password' => 'The password is incorrect.',
      'weak-password' => 'Use a stronger password.',
      _ => error.message ?? 'Authentication failed. Please try again.',
    };
  }
}

class AuthException implements Exception {
  const AuthException(this.message);

  final String message;

  @override
  String toString() => message;
}
