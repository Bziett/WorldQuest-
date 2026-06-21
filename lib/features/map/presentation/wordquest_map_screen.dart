import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:wordquest/core/navigation/app_route_observer.dart';
import 'package:wordquest/core/theme/app_theme.dart';
import 'package:wordquest/shared/models/world_models.dart';
import 'package:wordquest/features/battle/presentation/wordquest_battle_screen.dart';
import 'package:wordquest/shared/data/map_providers.dart';
import 'package:wordquest/shared/data/profile_providers.dart';

enum NodeStatus { locked, current, completed }

class WordQuestMapScreen extends ConsumerStatefulWidget {
  const WordQuestMapScreen({super.key, this.embedded = false, this.worldId});

  final bool embedded;
  final String? worldId;

  @override
  ConsumerState<WordQuestMapScreen> createState() => _WordQuestMapScreenState();
}

class _WordQuestMapScreenState extends ConsumerState<WordQuestMapScreen>
    with RouteAware {
  @override
  void dispose() {
    if (!widget.embedded) {
      appRouteObserver.unsubscribe(this);
    }
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (widget.embedded) {
      return;
    }
    final ModalRoute<dynamic>? route = ModalRoute.of(context);
    if (route is PageRoute) {
      appRouteObserver.subscribe(this, route);
    }
  }

  @override
  void didPopNext() {
    ref.read(worldMapControllerProvider.notifier).reload();
  }

  @override
  Widget build(BuildContext context) {
    final mapAsync = ref.watch(worldMapControllerProvider);
    final palette = context.palette;

    if (widget.embedded) {
      return _buildMapContent(mapAsync, embedded: true);
    }

    return Scaffold(
      backgroundColor: palette.background,
      appBar: AppBar(
        backgroundColor: palette.background,
        title: const Text('World Map'),
      ),
      body: _buildMapContent(mapAsync),
    );
  }

  Widget _buildMapContent(
    AsyncValue<WorldMapSnapshot> mapAsync, {
    bool embedded = false,
  }) {
    return mapAsync.when(
      data: (snapshot) {
        final int profileLevel = snapshot.profileLevel;
        final List<World> visibleWorlds = widget.worldId == null
            ? snapshot.worlds
            : snapshot.worlds
                  .where((world) => world.id == widget.worldId)
                  .toList();

        if (visibleWorlds.isEmpty) {
          return _buildEmptyState();
        }

        return ListView.separated(
          shrinkWrap: embedded,
          physics: embedded ? const NeverScrollableScrollPhysics() : null,
          padding: embedded ? EdgeInsets.zero : const EdgeInsets.all(20),
          itemCount: visibleWorlds.length,
          separatorBuilder: (context, index) => const SizedBox(height: 14),
          itemBuilder: (context, index) =>
              _buildWorldCard(snapshot, profileLevel, visibleWorlds[index]),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) => _buildErrorState(error.toString()),
    );
  }

  Widget _buildEmptyState() {
    final colorScheme = Theme.of(context).colorScheme;
    return Center(
      child: Text(
        'Chua co World nao duoc mo.',
        style: TextStyle(color: colorScheme.onSurfaceVariant),
      ),
    );
  }

  Widget _buildErrorState(String message) {
    final colorScheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Khong tai duoc World Map.',
              textAlign: TextAlign.center,
              style: TextStyle(color: colorScheme.onSurface),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: colorScheme.onSurfaceVariant,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () =>
                  ref.read(worldMapControllerProvider.notifier).reload(),
              child: const Text('Thu lai'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWorldCard(
    WorldMapSnapshot snapshot,
    int profileLevel,
    World world,
  ) {
    final colorScheme = Theme.of(context).colorScheme;
    final palette = context.palette;
    final WorldProgression? progression = _progressionForWorld(
      snapshot,
      world.id,
    );
    final int worldIndex = snapshot.worlds.indexWhere(
      (item) => item.id == world.id,
    );
    final WorldState worldState =
        progression?.worldState ??
        (worldIndex <= 0 ? WorldState.active : WorldState.locked);
    final String? nextWorldId = _nextWorldId(snapshot.worlds, world);

    final List<WorldNode> nodes =
        snapshot.nodes.where((node) => node.worldId == world.id).toList()
          ..sort((a, b) => a.orderIndex.compareTo(b.orderIndex));

    final int lastCompletedOrder = _resolveLastCompletedOrder(
      nodes,
      progression?.lastNodeId,
      worldState,
    );

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 22),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  world.name,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: palette.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              _buildWorldStateBadge(worldState),
            ],
          ),
          const SizedBox(height: 12),
          if (nodes.isEmpty)
            Text(
              'Chua co node trong world nay.',
              style: TextStyle(color: colorScheme.onSurfaceVariant),
            )
          else
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Column(
                children: [
                  for (int i = 0; i < nodes.length; i += 1)
                    () {
                      final WorldNode node = nodes[i];
                      final NodeStatus status = _resolveNodeStatus(
                        node,
                        worldState,
                        lastCompletedOrder,
                        profileLevel,
                      );

                      return _buildPathNode(
                        node: node,
                        status: status,
                        index: i,
                        isLast: i == nodes.length - 1,
                        onTap: () =>
                            _openNode(world, node, nextWorldId, status),
                      );
                    }(),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildWorldStateBadge(WorldState state) {
    final Color color = _worldStateColor(state);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.6)),
      ),
      child: Text(
        _worldStateLabel(state),
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildPathNode({
    required WorldNode node,
    required NodeStatus status,
    required int index,
    required bool isLast,
    VoidCallback? onTap,
  }) {
    final palette = context.palette;
    final Color color = _nodeStatusColor(status);
    final bool isBoss = node.nodeType == NodeType.boss;
    final bool isLocked = status == NodeStatus.locked;
    final bool isCompleted = status == NodeStatus.completed;
    final bool isCurrent = status == NodeStatus.current;
    final double alignment = <double>[-0.72, -0.18, 0.62, 0.12][index % 4];
    final IconData icon = isLocked
        ? Icons.lock_rounded
        : isCompleted
        ? Icons.check_rounded
        : isBoss
        ? Icons.shield_rounded
        : Icons.star_rounded;
    final String label = node.title ?? 'Node ${node.orderIndex}';
    final String statusLabel = isLocked
        ? 'Locked · Lv ${node.unlockLevel}'
        : isCompleted
        ? 'Practice'
        : isBoss
        ? 'Boss battle'
        : 'Start';

    final Widget nodeButton = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          width: isBoss ? 76 : 68,
          height: isBoss ? 76 : 68,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isLocked
                ? palette.surfaceSoft
                : isCompleted
                ? palette.success
                : color,
            border: Border.all(
              color: isCurrent
                  ? color.withValues(alpha: 0.45)
                  : palette.border.withValues(alpha: 0.7),
              width: isCurrent ? 7 : 3,
            ),
            boxShadow: isLocked
                ? null
                : [
                    BoxShadow(
                      color: color.withValues(alpha: 0.35),
                      blurRadius: 18,
                      offset: const Offset(0, 10),
                      spreadRadius: -6,
                    ),
                  ],
          ),
          child: Icon(
            icon,
            color: isLocked ? palette.textSecondary : Colors.white,
            size: isBoss ? 32 : 28,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          width: 128,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
          decoration: BoxDecoration(
            color: palette.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: palette.border),
          ),
          child: Column(
            children: [
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: isLocked ? palette.textSecondary : palette.textPrimary,
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                statusLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: isCurrent ? color : palette.textSecondary,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ],
    );

    final Widget tappableNode = isLocked || onTap == null
        ? nodeButton
        : InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(999),
            child: nodeButton,
          );

    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 4 : 20),
      child: Align(alignment: Alignment(alignment, 0), child: tappableNode),
    );
  }

  Future<void> _openNode(
    World world,
    WorldNode node,
    String? nextWorldId,
    NodeStatus status,
  ) async {
    if (status == NodeStatus.locked) {
      return;
    }

    final bool isReplay = status == NodeStatus.completed;

    final NodeCompletion? completion = await Navigator.of(context)
        .push<NodeCompletion>(
          MaterialPageRoute<NodeCompletion>(
            builder: (_) => WordQuestBattleScreen(
              world: world,
              node: node,
              nextWorldId: node.nodeType == NodeType.boss ? nextWorldId : null,
              isReplay: isReplay,
            ),
          ),
        );

    if (!mounted) {
      return;
    }

    if (completion != null) {
      ref.read(worldMapControllerProvider.notifier).reload();
      ref.read(profileControllerProvider.notifier).reload();
    }
  }

  String? _nextWorldId(List<World> worlds, World currentWorld) {
    final List<World> sorted = List<World>.from(worlds)
      ..sort((a, b) => a.orderIndex.compareTo(b.orderIndex));
    for (int i = 0; i < sorted.length; i += 1) {
      if (sorted[i].id == currentWorld.id) {
        if (i + 1 < sorted.length) {
          return sorted[i + 1].id;
        }
        return null;
      }
    }
    return null;
  }

  WorldProgression? _progressionForWorld(
    WorldMapSnapshot snapshot,
    String worldId,
  ) {
    for (final WorldProgression progression in snapshot.progressions) {
      if (progression.worldId == worldId) {
        return progression;
      }
    }
    return null;
  }

  int _resolveLastCompletedOrder(
    List<WorldNode> nodes,
    String? lastNodeId,
    WorldState worldState,
  ) {
    if (worldState != WorldState.active || lastNodeId == null) {
      return 0;
    }

    for (final WorldNode node in nodes) {
      if (node.id == lastNodeId) {
        return node.orderIndex;
      }
    }

    return 0;
  }

  NodeStatus _resolveNodeStatus(
    WorldNode node,
    WorldState worldState,
    int lastCompletedOrder,
    int profileLevel,
  ) {
    switch (worldState) {
      case WorldState.locked:
        return NodeStatus.locked;
      case WorldState.legacy:
        return NodeStatus.completed;
      case WorldState.active:
        if (node.orderIndex <= lastCompletedOrder) {
          return NodeStatus.completed;
        }
        if (node.orderIndex == lastCompletedOrder + 1) {
          if (node.unlockLevel > profileLevel) {
            return NodeStatus.locked;
          }
          return NodeStatus.current;
        }
        return NodeStatus.locked;
    }
  }

  Color _worldStateColor(WorldState state) {
    final colorScheme = Theme.of(context).colorScheme;
    final palette = context.palette;
    switch (state) {
      case WorldState.active:
        return colorScheme.primary;
      case WorldState.legacy:
        return palette.success;
      case WorldState.locked:
        return colorScheme.onSurfaceVariant;
    }
  }

  String _worldStateLabel(WorldState state) {
    switch (state) {
      case WorldState.active:
        return 'Active';
      case WorldState.legacy:
        return 'Legacy';
      case WorldState.locked:
        return 'Locked';
    }
  }

  Color _nodeStatusColor(NodeStatus status) {
    final colorScheme = Theme.of(context).colorScheme;
    final palette = context.palette;
    switch (status) {
      case NodeStatus.current:
        return colorScheme.primary;
      case NodeStatus.completed:
        return palette.success;
      case NodeStatus.locked:
        return colorScheme.onSurfaceVariant;
    }
  }
}
