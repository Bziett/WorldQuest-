import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:wordquest/core/services/supabase_service.dart';
import 'package:wordquest/core/utils/app_logger.dart';
import 'package:wordquest/shared/models/world_models.dart';

class WorldMapRepository {
  const WorldMapRepository();

  Future<WorldMapSnapshot> loadWorldMap() async {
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
        .select('level')
        .eq('id', user.id)
        .single();
    final int profileLevel = _toInt(profileRow['level'], fallback: 1);

    final List<dynamic> worldRows = await client
        .from('worlds')
        .select('id, code, name, order_index, theme_key, is_active')
        .eq('is_active', true)
        .order('order_index');

    final List<World> worlds =
        worldRows
            .map((row) => World.fromJson(row as Map<String, dynamic>))
            .toList()
          ..sort((a, b) {
            final int orderCompare = a.orderIndex.compareTo(b.orderIndex);
            if (orderCompare != 0) {
              return orderCompare;
            }
            return a.name.compareTo(b.name);
          });

    AppLogger.log('Loaded ${worlds.length} active worlds from Supabase.');

    if (worlds.isEmpty) {
      return const WorldMapSnapshot.empty();
    }

    final List<dynamic> nodeRows = await client
        .from('nodes')
        .select('id, world_id, node_type, order_index, unlock_level, title')
        .order('order_index');

    final Set<String> worldIds = worlds.map((world) => world.id).toSet();
    final List<WorldNode> nodes = nodeRows
        .map((row) => WorldNode.fromJson(row as Map<String, dynamic>))
        .where((node) => worldIds.contains(node.worldId))
        .toList();

    final List<dynamic> progressionRows = await client
        .from('progression')
        .select('profile_id, world_id, last_node_id, world_state')
        .eq('profile_id', user.id);

    final List<WorldProgression> progressions = progressionRows
        .map((row) => WorldProgression.fromJson(row as Map<String, dynamic>))
        .toList();

    return WorldMapSnapshot(
      worlds: worlds,
      nodes: nodes,
      progressions: progressions,
      profileLevel: profileLevel,
    );
  }

  Future<void> completeNode({
    required String worldId,
    required String nodeId,
    required bool isBoss,
    String? nextWorldId,
  }) async {
    final SupabaseClient? client = SupabaseService.client;
    if (client == null) {
      throw StateError('Supabase is not configured.');
    }

    final User? user = client.auth.currentUser;
    if (user == null) {
      throw StateError('No signed-in user.');
    }

    await client.from('progression').upsert(<String, dynamic>{
      'profile_id': user.id,
      'world_id': worldId,
      'last_node_id': nodeId,
      'world_state': isBoss ? 'legacy' : 'active',
    }, onConflict: 'profile_id,world_id');

    if (isBoss && nextWorldId != null) {
      await client.from('progression').upsert(<String, dynamic>{
        'profile_id': user.id,
        'world_id': nextWorldId,
        'world_state': 'active',
      }, onConflict: 'profile_id,world_id');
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
}
