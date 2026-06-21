import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wordquest/shared/data/inventory_repository.dart';
import 'package:wordquest/shared/models/inventory_models.dart';

final AutoDisposeProvider<InventoryRepository> inventoryRepositoryProvider =
    Provider.autoDispose<InventoryRepository>((ref) {
      return const InventoryRepository();
    });

final AutoDisposeAsyncNotifierProvider<InventoryController, InventorySnapshot>
inventoryControllerProvider =
    AsyncNotifierProvider.autoDispose<InventoryController, InventorySnapshot>(
      InventoryController.new,
    );

class InventoryController extends AutoDisposeAsyncNotifier<InventorySnapshot> {
  @override
  FutureOr<InventorySnapshot> build() {
    return ref.watch(inventoryRepositoryProvider).fetchSnapshot();
  }

  Future<void> reload() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() {
      return ref.read(inventoryRepositoryProvider).fetchSnapshot();
    });
  }

  Future<void> purchase(ShopItem item) async {
    final AsyncValue<InventorySnapshot> previous = state;
    state = const AsyncValue.loading();
    try {
      state = AsyncValue.data(
        await ref.read(inventoryRepositoryProvider).purchaseItem(item),
      );
    } catch (error, stackTrace) {
      state = previous;
      Error.throwWithStackTrace(error, stackTrace);
    }
  }
}
