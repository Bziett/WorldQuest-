part of 'wordquest_home_screen.dart';

enum NodeStatus { locked, current, completed }

Widget _buildHomeTopRow({
  required BuildContext context,
  required String displayName,
  required DateTime now,
  required String? avatarEmoji,
  required int streakDays,
  required int level,
  required int coins,
  required int gems,
  required VoidCallback onProfile,
  required VoidCallback onLogout,
  required void Function(int index) onNavTap,
}) {
  final palette = context.palette;
  final String dateLabel = _formatHomeDateTime(now);
  return Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              dateLabel,
              style: TextStyle(
                color: palette.textSecondary,
                fontSize: 14,
                fontWeight: FontWeight.w400,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Welcome back',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: palette.textPrimary,
                fontSize: 22,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Level $level · $streakDays day streak',
              style: TextStyle(
                color: palette.textSecondary,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
      const SizedBox(width: 12),
      InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: () => onNavTap(2),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          decoration: BoxDecoration(
            color: palette.warningSoft,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: palette.warning.withValues(alpha: 0.28),
              width: 1.1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(avatarEmoji ?? '🔥', style: const TextStyle(fontSize: 16)),
              const SizedBox(width: 6),
              Text(
                '$coins',
                style: TextStyle(
                  color: palette.warning,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
      const SizedBox(width: 6),
      InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: () => onNavTap(2),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          decoration: BoxDecoration(
            color: palette.brandSoft,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: palette.brand.withValues(alpha: 0.25),
              width: 1.1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.diamond_outlined, color: palette.brand, size: 15),
              const SizedBox(width: 5),
              Text(
                '$gems',
                style: TextStyle(
                  color: palette.brand,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
      const SizedBox(width: 4),
      IconButton(
        onPressed: onProfile,
        icon: const Icon(Icons.person_outline_rounded),
        color: palette.textPrimary,
        tooltip: 'Profile',
        style: IconButton.styleFrom(
          minimumSize: const Size(36, 36),
          padding: EdgeInsets.zero,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
      ),
      IconButton(
        onPressed: onLogout,
        icon: const Icon(Icons.logout_rounded),
        color: palette.textPrimary,
        tooltip: 'Dang xuat',
        style: IconButton.styleFrom(
          minimumSize: const Size(36, 36),
          padding: EdgeInsets.zero,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
      ),
    ],
  );
}

Widget _buildHomePasswordPrompt({
  required BuildContext context,
  required User? user,
  required VoidCallback? onSetPassword,
}) {
  if (user == null) {
    return const SizedBox.shrink();
  }

  final palette = context.palette;
  return Container(
    width: double.infinity,
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: palette.successSoft,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: palette.success.withValues(alpha: 0.22)),
    ),
    child: Row(
      children: [
        Icon(Icons.password_rounded, color: palette.success),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            'Tài khoản này chưa có mật khẩu Email/Password.',
            style: TextStyle(
              color: palette.textPrimary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        TextButton(onPressed: onSetPassword, child: const Text('Đặt mật khẩu')),
      ],
    ),
  );
}

Widget _buildHomeWorldsSection({
  required BuildContext context,
  required List<_WorldCardData> worlds,
  required VoidCallback onSeeAll,
  required ValueChanged<String> onWorldSelected,
}) {
  final palette = context.palette;
  return Container(
    width: double.infinity,
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: palette.surface,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: palette.border),
      boxShadow: [
        BoxShadow(
          color: palette.shadow.withValues(alpha: 0.18),
          blurRadius: 24,
          offset: Offset(0, 10),
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _HomeSectionHeader(
          title: 'Worlds (${worlds.length})',
          actionLabel: 'See all',
          onAction: onSeeAll,
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 236,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: worlds.length,
            separatorBuilder: (context, index) => const SizedBox(width: 12),
            itemBuilder: (context, index) => _HomeWorldCard(
              worlds[index],
              onTap: () => onWorldSelected(worlds[index].worldId),
            ),
          ),
        ),
      ],
    ),
  );
}

Widget _buildEmbeddedWorldMapSection({
  required BuildContext context,
  required String? selectedWorldId,
}) {
  final palette = context.palette;
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          Expanded(
            child: Text(
              'World Map',
              style: TextStyle(
                color: palette.textPrimary,
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          Text(
            'Choose a node',
            style: TextStyle(
              color: palette.textSecondary,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
      const SizedBox(height: 12),
      WordQuestMapScreen(embedded: true, worldId: selectedWorldId),
    ],
  );
}

List<_WorldCardData> _buildHomeWorldCards(
  WorldMapSnapshot snapshot,
  int profileLevel,
  String? selectedWorldId,
) {
  final List<_WorldCardData> cards = <_WorldCardData>[];
  for (int index = 0; index < snapshot.worlds.length; index += 1) {
    final World world = snapshot.worlds[index];
    final WorldProgression? progression = _progressionForWorld(
      snapshot,
      world.id,
    );
    final WorldState worldState =
        progression?.worldState ??
        (index == 0 ? WorldState.active : WorldState.locked);
    final List<WorldNode> nodes = _nodesForWorld(snapshot, world.id);
    final int completedCount = _countCompletedNodes(
      nodes,
      progression,
      worldState,
      profileLevel,
    );
    final int totalCount = nodes.length;
    final int unlockLevel = _firstUnlockLevel(nodes);
    final String progressText = totalCount == 0
        ? 'No nodes yet'
        : '$completedCount/$totalCount levels';
    final String subtitle = worldState == WorldState.locked
        ? 'Unlocks at Lv $unlockLevel'
        : _worldSubtitle(worldState, world, nodes);

    cards.add(
      _WorldCardData(
        title: world.name,
        worldId: world.id,
        subtitle: subtitle,
        progressText: progressText,
        accent: _accentForWorld(index, world.themeKey),
        accentEnd: _accentEndForWorld(index, world.themeKey),
        icon: _iconForWorld(world, index),
        locked: worldState == WorldState.locked,
        selected: world.id == selectedWorldId,
        badge: 'W${index + 1}',
      ),
    );
  }
  return cards;
}

Widget _buildHomeBottomNavigationBar({
  required BuildContext context,
  required int selectedIndex,
  required ValueChanged<int> onDestinationSelected,
}) {
  final palette = context.palette;
  return NavigationBarTheme(
    data: NavigationBarThemeData(
      backgroundColor: palette.surface.withValues(alpha: 0.96),
      indicatorColor: palette.brandSoft,
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final bool selected = states.contains(WidgetState.selected);
        return TextStyle(
          color: selected ? palette.brand : palette.textSecondary,
          fontSize: 13,
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
        );
      }),
    ),
    child: NavigationBar(
      height: 72,
      selectedIndex: selectedIndex,
      onDestinationSelected: onDestinationSelected,
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.language_outlined),
          selectedIcon: Icon(Icons.language_rounded),
          label: 'Worlds',
        ),
        NavigationDestination(
          icon: Icon(Icons.bolt_outlined),
          selectedIcon: Icon(Icons.bolt_rounded),
          label: 'Speedrun',
        ),
        NavigationDestination(
          icon: Icon(Icons.person_outline_rounded),
          selectedIcon: Icon(Icons.person_rounded),
          label: 'Profile',
        ),
        NavigationDestination(
          icon: Icon(Icons.settings_outlined),
          selectedIcon: Icon(Icons.settings_rounded),
          label: 'Settings',
        ),
      ],
    ),
  );
}

World activeOrFirstWorld(WorldMapSnapshot snapshot) {
  for (final World world in snapshot.worlds) {
    final WorldProgression? progression = _progressionForWorld(
      snapshot,
      world.id,
    );
    if (progression?.worldState == WorldState.active) {
      return world;
    }
  }
  return snapshot.worlds.first;
}

List<WorldNode> _nodesForWorld(WorldMapSnapshot snapshot, String worldId) {
  final List<WorldNode> nodes = snapshot.nodes
      .where((node) => node.worldId == worldId)
      .toList();
  nodes.sort((a, b) => a.orderIndex.compareTo(b.orderIndex));
  return nodes;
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

int _countCompletedNodes(
  List<WorldNode> nodes,
  WorldProgression? progression,
  WorldState worldState,
  int profileLevel,
) {
  if (worldState == WorldState.legacy) {
    return nodes.length;
  }
  final int lastCompletedOrder = _resolveLastCompletedOrder(
    nodes,
    progression?.lastNodeId,
    worldState,
  );
  int count = 0;
  for (final WorldNode node in nodes) {
    final NodeStatus status = _resolveNodeStatus(
      node,
      worldState,
      lastCompletedOrder,
      profileLevel,
    );
    if (status == NodeStatus.completed) {
      count += 1;
    }
  }
  return count;
}

int _firstUnlockLevel(List<WorldNode> nodes) {
  if (nodes.isEmpty) {
    return 1;
  }
  int minLevel = nodes.first.unlockLevel;
  for (final WorldNode node in nodes.skip(1)) {
    if (node.unlockLevel < minLevel) {
      minLevel = node.unlockLevel;
    }
  }
  return minLevel;
}

String _worldSubtitle(
  WorldState worldState,
  World world,
  List<WorldNode> nodes,
) {
  switch (worldState) {
    case WorldState.active:
      return nodes.isEmpty ? 'Active world' : 'Ready to continue';
    case WorldState.legacy:
      return 'Completed world';
    case WorldState.locked:
      return 'Unlock to begin';
  }
}

String nodeSubtitle(NodeStatus status, WorldNode node) {
  switch (status) {
    case NodeStatus.completed:
      return 'Completed · Lv ${node.unlockLevel}';
    case NodeStatus.current:
      return 'Continue · Lv ${node.unlockLevel}';
    case NodeStatus.locked:
      return 'Locked · Lv ${node.unlockLevel}';
  }
}

Color _accentForWorld(int index, String? themeKey) {
  switch (themeKey) {
    case 'city':
      return const Color(0xFF615FFF);
    case 'tech':
      return const Color(0xFF00BC7D);
    case 'cafe':
      return const Color(0xFFFE9A00);
    case 'night':
      return const Color(0xFFF6339A);
    default:
      return <Color>[
        const Color(0xFF615FFF),
        const Color(0xFF00BC7D),
        const Color(0xFFFE9A00),
        const Color(0xFFF6339A),
      ][index % 4];
  }
}

Color _accentEndForWorld(int index, String? themeKey) {
  switch (themeKey) {
    case 'city':
      return const Color(0xFF8E51FF);
    case 'tech':
      return const Color(0xFF00BBA7);
    case 'cafe':
      return const Color(0xFFFF6900);
    case 'night':
      return const Color(0xFFFF2056);
    default:
      return <Color>[
        const Color(0xFF8E51FF),
        const Color(0xFF00BBA7),
        const Color(0xFFFF6900),
        const Color(0xFFFF2056),
      ][index % 4];
  }
}

String _iconForWorld(World world, int index) {
  final String name = world.name.toLowerCase();
  if (name.contains('city')) return '🏙️';
  if (name.contains('tech')) return '🧪';
  if (name.contains('cafe') || name.contains('café')) return '☕';
  if (name.contains('night')) return '🌃';
  return <String>['✨', '📚', '🎯', '🗺️'][index % 4];
}

class _HomeSectionHeader extends StatelessWidget {
  const _HomeSectionHeader({
    required this.title,
    required this.actionLabel,
    required this.onAction,
  });

  final String title;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: TextStyle(
            color: palette.textPrimary,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
        TextButton(
          onPressed: onAction,
          style: TextButton.styleFrom(
            foregroundColor: palette.brand,
            padding: EdgeInsets.zero,
            minimumSize: Size.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: Text(actionLabel),
        ),
      ],
    );
  }
}

class _HomeWorldCard extends StatelessWidget {
  const _HomeWorldCard(this.data, {required this.onTap});

  final _WorldCardData data;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final Color cardBorder = data.locked
        ? palette.border
        : data.selected
        ? data.accent
        : data.accent.withValues(alpha: 0.45);
    final Color progressColor = data.locked
        ? palette.textSecondary
        : palette.textPrimary.withValues(alpha: 0.78);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: 180,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: data.selected ? palette.brandSoft : palette.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: cardBorder,
            width: data.selected ? 1.8 : 1.1,
          ),
          boxShadow: [
            BoxShadow(
              color: data.locked
                  ? palette.shadow.withValues(alpha: 0.16)
                  : data.accent.withValues(alpha: data.selected ? 0.32 : 0.22),
              blurRadius: data.locked ? 12 : 22,
              offset: const Offset(0, 8),
              spreadRadius: data.locked ? 0 : -8,
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [data.accent, data.accentEnd],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: data.accent.withValues(alpha: 0.24),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      data.icon,
                      style: const TextStyle(fontSize: 24),
                    ),
                  ),
                ),
                const Spacer(),
                if (data.badge != null)
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: palette.background,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: palette.border),
                    ),
                    child: Center(
                      child: Text(
                        data.badge!,
                        style: TextStyle(
                          color: palette.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              data.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: palette.textPrimary,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              data.subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: palette.textSecondary,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              data.progressText,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: progressColor,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
            if (data.locked) ...[
              const SizedBox(height: 8),
              Container(
                height: 6,
                decoration: BoxDecoration(
                  color: palette.border.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    width: 56,
                    decoration: BoxDecoration(
                      color: palette.border,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

Widget buildJourneyStep(BuildContext context, int index, JourneyStepData data) {
  final palette = context.palette;
  final bool isLeft = index.isEven;
  final EdgeInsets cardMargin = EdgeInsets.only(
    left: isLeft ? 0 : 52,
    right: isLeft ? 52 : 0,
    bottom: 22,
  );

  final Color nodeBorder = data.completed ? palette.success : palette.border;

  final Widget node = Container(
    width: 56,
    height: 56,
    decoration: BoxDecoration(
      color: data.completed ? palette.success : palette.surfaceSoft,
      shape: BoxShape.circle,
      border: Border.all(color: nodeBorder, width: 1.1),
      boxShadow: data.completed
          ? [
              BoxShadow(
                color: palette.success.withValues(alpha: 0.3),
                blurRadius: 14,
                offset: const Offset(0, 6),
                spreadRadius: -4,
              ),
            ]
          : null,
    ),
    child: Center(
      child: Text(
        data.completed ? '✓' : (data.locked ? '🔒' : '•'),
        style: TextStyle(
          color: data.completed ? Colors.white : palette.textSecondary,
          fontWeight: FontWeight.w800,
          fontSize: 18,
        ),
      ),
    ),
  );

  final Widget text = Column(
    crossAxisAlignment: isLeft
        ? CrossAxisAlignment.start
        : CrossAxisAlignment.end,
    children: [
      Text(
        data.title,
        textAlign: isLeft ? TextAlign.left : TextAlign.right,
        style: TextStyle(
          color: palette.textPrimary,
          fontSize: 16,
          fontWeight: FontWeight.w700,
        ),
      ),
      const SizedBox(height: 4),
      Text(
        data.subtitle,
        textAlign: isLeft ? TextAlign.left : TextAlign.right,
        style: TextStyle(
          color: data.active
              ? palette.brand
              : (data.locked ? palette.textSecondary : palette.success),
          fontSize: 13,
          fontWeight: FontWeight.w500,
        ),
      ),
    ],
  );

  return Container(
    margin: cardMargin,
    child: Row(
      children: isLeft
          ? [node, const SizedBox(width: 12), Expanded(child: text)]
          : [Expanded(child: text), const SizedBox(width: 12), node],
    ),
  );
}

class _WorldCardData {
  const _WorldCardData({
    required this.title,
    required this.worldId,
    required this.subtitle,
    required this.progressText,
    required this.accent,
    required this.accentEnd,
    required this.icon,
    this.locked = false,
    this.selected = false,
    this.badge,
  });

  final String title;
  final String worldId;
  final String subtitle;
  final String progressText;
  final Color accent;
  final Color accentEnd;
  final String icon;
  final bool locked;
  final bool selected;
  final String? badge;
}

class JourneyStepData {
  const JourneyStepData({
    required this.title,
    required this.subtitle,
    required this.completed,
    required this.xp,
    this.locked = false,
    this.active = false,
  });

  final String title;
  final String subtitle;
  final bool completed;
  final String xp;
  final bool locked;
  final bool active;
}

String _formatHomeDateTime(DateTime dateTime) {
  const List<String> weekdays = <String>[
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];
  const List<String> months = <String>[
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  final String hour = dateTime.hour.toString().padLeft(2, '0');
  final String minute = dateTime.minute.toString().padLeft(2, '0');
  return '${weekdays[dateTime.weekday - 1]} · '
      '${months[dateTime.month - 1]} ${dateTime.day} · '
      '$hour:$minute';
}
