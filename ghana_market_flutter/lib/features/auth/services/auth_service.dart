import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../../core/services/backend_bootstrap.dart';
import '../../../core/services/firebase_firestore_service.dart';
import '../models/app_user.dart';

class PhoneVerificationResult {
  const PhoneVerificationResult({
    required this.autoCompleted,
    this.verificationId,
    this.resendToken,
  });

  final bool autoCompleted;
  final String? verificationId;
  final int? resendToken;
}

class AuthService {
  AuthService({
    FirebaseAuth? firebaseAuth,
    FirebaseFirestoreService? firestoreService,
  })  : _firebaseAuth = firebaseAuth,
        _firestoreService = firestoreService ?? FirebaseFirestoreService();

  final FirebaseAuth? _firebaseAuth;
  final FirebaseFirestoreService _firestoreService;
  bool _googleInitialized = false;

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

      await _upsertAuthProfile(
        user,
        displayName: name,
      );
    } on FirebaseAuthException catch (error) {
      throw AuthException(_readableFirebaseMessage(error));
    }
  }

  Future<void> signInWithGoogle() async {
    try {
      await _ensureGoogleInitialized();

      if (!GoogleSignIn.instance.supportsAuthenticate()) {
        throw const AuthException(
          'Google sign-in needs a platform sign-in button here. Try Android, iOS, or macOS, or add the web Google button flow.',
        );
      }

      final googleUser = await GoogleSignIn.instance.authenticate();
      final googleAuth = googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        idToken: googleAuth.idToken,
      );

      final userCredential = await _auth.signInWithCredential(credential);
      final user = userCredential.user;
      if (user == null) {
        throw const AuthException('Google sign-in failed. Try again.');
      }

      await _upsertAuthProfile(user);
    } on GoogleSignInException catch (error) {
      if (error.code == GoogleSignInExceptionCode.canceled) {
        throw const AuthException('Google sign-in was cancelled.');
      }

      throw AuthException('Google sign-in failed: ${error.description}');
    } on FirebaseAuthException catch (error) {
      throw AuthException(_readableFirebaseMessage(error));
    }
  }

  Future<PhoneVerificationResult> startPhoneVerification({
    required String phoneNumber,
    String? displayName,
    int? resendToken,
  }) async {
    final completer = Completer<PhoneVerificationResult>();

    try {
      await _auth.verifyPhoneNumber(
        phoneNumber: _normalizePhoneNumber(phoneNumber),
        forceResendingToken: resendToken,
        timeout: const Duration(seconds: 60),
        verificationCompleted: (credential) async {
          try {
            final userCredential = await _auth.signInWithCredential(credential);
            final user = userCredential.user;
            if (user == null) {
              throw const AuthException('Phone sign-in failed. Try again.');
            }

            await _upsertAuthProfile(user, displayName: displayName);

            if (!completer.isCompleted) {
              completer.complete(
                const PhoneVerificationResult(autoCompleted: true),
              );
            }
          } catch (error, stackTrace) {
            if (!completer.isCompleted) {
              completer.completeError(error, stackTrace);
            }
          }
        },
        verificationFailed: (error) {
          if (!completer.isCompleted) {
            completer.completeError(
              AuthException(_readableFirebaseMessage(error)),
            );
          }
        },
        codeSent: (verificationId, token) {
          if (!completer.isCompleted) {
            completer.complete(
              PhoneVerificationResult(
                autoCompleted: false,
                verificationId: verificationId,
                resendToken: token,
              ),
            );
          }
        },
        codeAutoRetrievalTimeout: (_) {},
      );

      return completer.future;
    } on FirebaseAuthException catch (error) {
      throw AuthException(_readableFirebaseMessage(error));
    }
  }

  Future<void> confirmPhoneCode({
    required String verificationId,
    required String smsCode,
    String? displayName,
  }) async {
    try {
      final credential = PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode: smsCode.trim(),
      );

      final userCredential = await _auth.signInWithCredential(credential);
      final user = userCredential.user;
      if (user == null) {
        throw const AuthException('Phone sign-in failed. Try again.');
      }

      await _upsertAuthProfile(user, displayName: displayName);
    } on FirebaseAuthException catch (error) {
      throw AuthException(_readableFirebaseMessage(error));
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }

  Future<void> _ensureGoogleInitialized() async {
    if (_googleInitialized) {
      return;
    }

    await GoogleSignIn.instance.initialize();
    _googleInitialized = true;
  }

  Future<void> _upsertAuthProfile(
    User user, {
    String? displayName,
  }) async {
    final trimmedName = displayName?.trim();
    final profileName = trimmedName != null && trimmedName.isNotEmpty
        ? trimmedName
        : user.displayName;

    if (trimmedName != null && trimmedName.isNotEmpty) {
      await user.updateDisplayName(trimmedName);
    }

    // Firebase Auth stores identity; Firestore stores marketplace profile
    // fields that will grow over time with delivery and seller preferences.
    await _firestoreService.upsertUserProfile(
      uid: user.uid,
      data: {
        'displayName': profileName,
        'email': user.email,
        'phoneNumber': user.phoneNumber,
        'photoUrl': user.photoURL,
        'role': 'customer',
      },
    );
  }

  String _normalizePhoneNumber(String phoneNumber) {
    final compact = phoneNumber.trim().replaceAll(RegExp(r'\s+|-'), '');
    if (compact.startsWith('+')) {
      return compact;
    }

    if (compact.startsWith('0')) {
      return '+233${compact.substring(1)}';
    }

    return '+233$compact';
  }

  String _readableFirebaseMessage(FirebaseAuthException error) {
    final rawMessage = error.message?.toLowerCase() ?? '';

    if (error.code == 'internal-error' &&
        rawMessage.contains('configuration_not_found')) {
      return 'Firebase Authentication is not configured for this app. Enable Email/Password sign-in in the Firebase console, then rebuild the app.';
    }

    return switch (error.code) {
      'email-already-in-use' => 'An account already exists for this email.',
      'invalid-email' => 'Enter a valid email address.',
      'internal-error' =>
        'Firebase returned an internal configuration error. Check that Authentication is enabled for this Firebase project.',
      'invalid-phone-number' =>
        'Enter a valid phone number, for example +233501234567.',
      'invalid-verification-code' => 'The SMS code is incorrect.',
      'operation-not-allowed' =>
        'This sign-in method is disabled. Enable it in Firebase Authentication.',
      'quota-exceeded' =>
        'SMS quota has been exceeded for this Firebase project.',
      'too-many-requests' => 'Too many attempts. Wait a bit, then try again.',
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
