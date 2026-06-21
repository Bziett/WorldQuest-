import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wordquest/shared/data/profile_repository.dart';
import 'package:wordquest/shared/models/profile_models.dart';

final AutoDisposeProvider<ProfileRepository> profileRepositoryProvider =
    Provider.autoDispose<ProfileRepository>((ref) {
  return const ProfileRepository();
});

final AutoDisposeAsyncNotifierProvider<ProfileController, ProfileSnapshot>
    profileControllerProvider =
    AsyncNotifierProvider.autoDispose<ProfileController, ProfileSnapshot>(
  ProfileController.new,
);

class ProfileController extends AutoDisposeAsyncNotifier<ProfileSnapshot> {
  @override
  FutureOr<ProfileSnapshot> build() async {
    return ref.watch(profileRepositoryProvider).fetchSnapshot();
  }

  Future<void> reload() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() {
      return ref.read(profileRepositoryProvider).fetchSnapshot();
    });
  }
}
