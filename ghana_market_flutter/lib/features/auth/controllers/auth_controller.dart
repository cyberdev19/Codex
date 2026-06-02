import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/app_user.dart';
import '../services/auth_service.dart';

final authServiceProvider = Provider<AuthService>((ref) {
  return AuthService();
});

final authStateProvider = StreamProvider<AppUser?>((ref) {
  return ref.watch(authServiceProvider).authStateChanges();
});

final authControllerProvider =
    NotifierProvider<AuthController, AsyncValue<void>>(AuthController.new);

class AuthController extends Notifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() {
    return const AsyncData(null);
  }

  Future<bool> signIn({
    required String email,
    required String password,
  }) async {
    return _runAuthAction(() {
      return _authService.signIn(email: email, password: password);
    });
  }

  Future<bool> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    return _runAuthAction(() {
      return _authService.signUp(
        name: name,
        email: email,
        password: password,
      );
    });
  }

  Future<bool> signInWithGoogle() async {
    return _runAuthAction(_authService.signInWithGoogle);
  }

  Future<PhoneVerificationResult?> startPhoneVerification({
    required String phoneNumber,
    String? displayName,
    int? resendToken,
  }) async {
    state = const AsyncLoading();

    try {
      final result = await _authService.startPhoneVerification(
        phoneNumber: phoneNumber,
        displayName: displayName,
        resendToken: resendToken,
      );
      state = const AsyncData(null);
      return result;
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
      return null;
    }
  }

  Future<bool> confirmPhoneCode({
    required String verificationId,
    required String smsCode,
    String? displayName,
  }) async {
    return _runAuthAction(() {
      return _authService.confirmPhoneCode(
        verificationId: verificationId,
        smsCode: smsCode,
        displayName: displayName,
      );
    });
  }

  Future<void> signOut() async {
    state = const AsyncLoading();

    try {
      await ref.read(authServiceProvider).signOut();
      state = const AsyncData(null);
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
    }
  }

  Future<bool> _runAuthAction(Future<void> Function() action) async {
    state = const AsyncLoading();

    try {
      await action();
      state = const AsyncData(null);
      return true;
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
      return false;
    }
  }

  AuthService get _authService => ref.read(authServiceProvider);
}
