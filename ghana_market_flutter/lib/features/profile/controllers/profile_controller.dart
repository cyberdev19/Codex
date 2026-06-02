import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/controllers/auth_controller.dart';
import '../models/profile_model.dart';
import '../services/profile_service.dart';

final profileServiceProvider = Provider<ProfileService>((ref) {
  return ProfileService();
});

final profileControllerProvider =
    AsyncNotifierProvider<ProfileController, ShopperProfile>(
  ProfileController.new,
);

class ProfileController extends AsyncNotifier<ShopperProfile> {
  @override
  Future<ShopperProfile> build() async {
    final user = await ref.watch(authStateProvider.future);
    if (user == null) {
      throw StateError('You must be signed in to load a profile.');
    }

    return ref.read(profileServiceProvider).fetchProfile(
          uid: user.uid,
          email: user.email,
          displayName: user.displayName,
        );
  }

  Future<void> refreshProfile() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(build);
  }

  Future<bool> saveProfile({
    required String displayName,
    required String location,
    required String phoneNumber,
  }) async {
    final current = state.asData?.value;
    if (current == null) {
      return false;
    }

    state = const AsyncLoading();

    try {
      final updated = current.copyWith(
        displayName: displayName.trim(),
        location: location.trim(),
        phoneNumber: phoneNumber.trim(),
      );

      final saved = await ref.read(profileServiceProvider).saveProfile(updated);
      state = AsyncData(saved);
      return true;
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
      return false;
    }
  }
}
