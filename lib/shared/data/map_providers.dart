import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wordquest/shared/data/world_map_repository.dart';
import 'package:wordquest/shared/models/world_models.dart';

final AutoDisposeProvider<WorldMapRepository> worldMapRepositoryProvider =
    Provider.autoDispose<WorldMapRepository>((ref) {
  return const WorldMapRepository();
});

final AutoDisposeAsyncNotifierProvider<WorldMapController, WorldMapSnapshot>
    worldMapControllerProvider =
    AsyncNotifierProvider.autoDispose<WorldMapController, WorldMapSnapshot>(
  WorldMapController.new,
);

class WorldMapController extends AutoDisposeAsyncNotifier<WorldMapSnapshot> {
  @override
  FutureOr<WorldMapSnapshot> build() async {
    return ref.watch(worldMapRepositoryProvider).loadWorldMap();
  }

  Future<void> reload() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() {
      return ref.read(worldMapRepositoryProvider).loadWorldMap();
    });
  }

  Future<void> completeNode({
    required String worldId,
    required String nodeId,
    required bool isBoss,
    String? nextWorldId,
  }) async {
    await ref.read(worldMapRepositoryProvider).completeNode(
      worldId: worldId,
      nodeId: nodeId,
      isBoss: isBoss,
      nextWorldId: nextWorldId,
    );
    // After completion, reload the map state
    await reload();
  }
}
