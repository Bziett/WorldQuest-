enum WorldState { locked, active, legacy }

enum NodeType { battle, boss }

WorldState _worldStateFrom(String? value) {
  switch (value) {
    case 'active':
      return WorldState.active;
    case 'legacy':
      return WorldState.legacy;
    case 'locked':
    default:
      return WorldState.locked;
  }
}

NodeType _nodeTypeFrom(String? value) {
  switch (value) {
    case 'boss':
      return NodeType.boss;
    case 'battle':
    default:
      return NodeType.battle;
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

class World {
  const World({
    required this.id,
    required this.code,
    required this.name,
    required this.orderIndex,
    this.themeKey,
  });

  final String id;
  final String code;
  final String name;
  final int orderIndex;
  final String? themeKey;

  factory World.fromJson(Map<String, dynamic> json) {
    return World(
      id: json['id'] as String? ?? '',
      code: json['code'] as String? ?? '',
      name: json['name'] as String? ?? '',
      orderIndex: _toInt(json['order_index']),
      themeKey: json['theme_key'] as String?,
    );
  }
}

class WorldNode {
  const WorldNode({
    required this.id,
    required this.worldId,
    required this.nodeType,
    required this.orderIndex,
    required this.unlockLevel,
    this.title,
  });

  final String id;
  final String worldId;
  final NodeType nodeType;
  final int orderIndex;
  final int unlockLevel;
  final String? title;

  factory WorldNode.fromJson(Map<String, dynamic> json) {
    return WorldNode(
      id: json['id'] as String? ?? '',
      worldId: json['world_id'] as String? ?? '',
      nodeType: _nodeTypeFrom(json['node_type'] as String?),
      orderIndex: _toInt(json['order_index']),
      unlockLevel: _toInt(json['unlock_level'], fallback: 1),
      title: json['title'] as String?,
    );
  }
}

class WorldProgression {
  const WorldProgression({
    required this.profileId,
    required this.worldId,
    required this.worldState,
    this.lastNodeId,
  });

  final String profileId;
  final String worldId;
  final String? lastNodeId;
  final WorldState worldState;

  factory WorldProgression.fromJson(Map<String, dynamic> json) {
    return WorldProgression(
      profileId: json['profile_id'] as String? ?? '',
      worldId: json['world_id'] as String? ?? '',
      lastNodeId: json['last_node_id'] as String?,
      worldState: _worldStateFrom(json['world_state'] as String?),
    );
  }
}

class NodeCompletion {
  const NodeCompletion({
    required this.worldId,
    required this.nodeId,
    required this.passed,
    required this.isBoss,
    this.nextWorldId,
  });

  final String worldId;
  final String nodeId;
  final bool passed;
  final bool isBoss;
  final String? nextWorldId;
}

class WorldMapSnapshot {
  const WorldMapSnapshot({
    required this.worlds,
    required this.nodes,
    required this.progressions,
    required this.profileLevel,
  });

  const WorldMapSnapshot.empty()
    : worlds = const [],
      nodes = const [],
      progressions = const [],
      profileLevel = 1;

  final List<World> worlds;
  final List<WorldNode> nodes;
  final List<WorldProgression> progressions;
  final int profileLevel;
}
