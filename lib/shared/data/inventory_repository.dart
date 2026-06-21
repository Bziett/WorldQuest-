import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:wordquest/core/services/supabase_service.dart';
import 'package:wordquest/shared/models/inventory_models.dart';

class InventoryRepository {
  const InventoryRepository();

  Future<InventorySnapshot> fetchSnapshot() async {
    final SupabaseClient? client = SupabaseService.client;
    if (client == null) {
      throw StateError('Supabase is not configured.');
    }

    final User? user = client.auth.currentUser;
    if (user == null) {
      throw StateError('No signed-in user.');
    }

    final Map<String, dynamic> profileRow = await client
        .from('profiles')
        .select('coins, gems')
        .eq('id', user.id)
        .single();

    final List<dynamic> itemRows = await client
        .from('items')
        .select(
          'id, code, name, description, item_type, price_coins, price_gems, is_active',
        )
        .eq('is_active', true)
        .order('item_type')
        .order('price_coins');

    final List<dynamic> inventoryRows = await client
        .from('inventory')
        .select(
          'quantity, items(id, code, name, description, item_type, price_coins, price_gems, is_active)',
        )
        .eq('profile_id', user.id)
        .order('updated_at', ascending: false);

    return InventorySnapshot(
      items: itemRows
          .map((row) => ShopItem.fromJson(row as Map<String, dynamic>))
          .where((item) => item.id.isNotEmpty)
          .toList(),
      inventory: inventoryRows
          .map((row) => InventoryEntry.fromJson(row as Map<String, dynamic>))
          .where((entry) => entry.item.id.isNotEmpty)
          .toList(),
      coins: _toInt(profileRow['coins']),
      gems: _toInt(profileRow['gems']),
    );
  }

  Future<InventorySnapshot> purchaseItem(ShopItem item) async {
    final SupabaseClient? client = SupabaseService.client;
    if (client == null) {
      throw StateError('Supabase is not configured.');
    }

    final User? user = client.auth.currentUser;
    if (user == null) {
      throw StateError('No signed-in user.');
    }

    await client.rpc<void>(
      'purchase_item',
      params: <String, dynamic>{'target_item_id': item.id},
    );

    return fetchSnapshot();
  }
}

int _toInt(dynamic value, {int fallback = 0}) {
  if (value is int) {
    return value;
  }
  if (value is num) {
    return value.toInt();
  }
  return int.tryParse(value?.toString() ?? '') ?? fallback;
}
