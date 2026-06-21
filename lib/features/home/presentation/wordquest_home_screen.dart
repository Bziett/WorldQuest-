import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wordquest/features/auth/data/services/auth_service.dart';
import 'package:wordquest/features/auth/presentation/password_update_screen.dart';
import 'package:wordquest/features/auth/presentation/welcome_screen.dart';
import 'package:wordquest/features/map/presentation/wordquest_map_screen.dart';
import 'package:wordquest/features/speed_run/presentation/wordquest_speed_run_intro_screen.dart';
import 'package:wordquest/features/profile/presentation/wordquest_profile_screen.dart';
import 'package:wordquest/features/settings/presentation/settings_screen.dart';
import 'package:wordquest/core/theme/app_theme.dart';
import 'package:wordquest/shared/data/map_providers.dart';
import 'package:wordquest/shared/data/profile_providers.dart';
import 'package:wordquest/shared/models/profile_models.dart';
import 'package:wordquest/shared/models/world_models.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

part 'wordquest_home_sections.dart';

class WordQuestHomeScreen extends ConsumerStatefulWidget {
  const WordQuestHomeScreen({super.key, required this.displayName});

  final String displayName;

  @override
  ConsumerState<WordQuestHomeScreen> createState() =>
      _WordQuestHomeScreenState();
}

class _WordQuestHomeScreenState extends ConsumerState<WordQuestHomeScreen> {
  final GlobalKey _worldMapKey = GlobalKey();
  bool _passwordWasSetInSession = false;
  int _selectedNavIndex = 0;
  String? _selectedWorldId;
  late DateTime _now;
  Timer? _clockTimer;

  @override
  void initState() {
    super.initState();
    _now = DateTime.now();
    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _now = DateTime.now();
      });
    });
  }

  @override
  void dispose() {
    _clockTimer?.cancel();
    super.dispose();
  }

  Future<void> _openSetPassword(User user) async {
    final bool? didSetPassword = await Navigator.push<bool>(
      context,
      MaterialPageRoute<bool>(
        builder: (_) =>
            PasswordUpdateScreen.setForCurrentAccount(email: user.email!),
      ),
    );

    if (!mounted) {
      return;
    }

    if (didSetPassword == true) {
      setState(() {
        _passwordWasSetInSession = true;
      });
    }
  }

  Future<void> _signOut(BuildContext context) async {
    await AuthService.signOut();
    if (!context.mounted) {
      return;
    }
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const WelcomeScreen()),
      (Route<dynamic> route) => false,
    );
  }

  void _scrollToWorldMap() {
    final BuildContext? mapContext = _worldMapKey.currentContext;
    if (mapContext == null) {
      return;
    }

    Scrollable.ensureVisible(
      mapContext,
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
      alignment: 0.05,
    );
  }

  String? _resolveSelectedWorldId(WorldMapSnapshot snapshot) {
    if (snapshot.worlds.isEmpty) {
      return null;
    }
    final String? selectedWorldId = _selectedWorldId;
    if (selectedWorldId != null &&
        snapshot.worlds.any((world) => world.id == selectedWorldId)) {
      return selectedWorldId;
    }

    for (final World world in snapshot.worlds) {
      WorldProgression? progression;
      for (final WorldProgression item in snapshot.progressions) {
        if (item.worldId == world.id) {
          progression = item;
          break;
        }
      }
      if (progression?.worldState == WorldState.active) {
        return world.id;
      }
    }

    return snapshot.worlds.first.id;
  }

  Widget _buildLoadingState() {
    return const Center(child: CircularProgressIndicator());
  }

  Widget _buildErrorState({
    required String title,
    required Object error,
    required VoidCallback onRetry,
  }) {
    final palette = context.palette;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: palette.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              error.toString(),
              textAlign: TextAlign.center,
              style: TextStyle(color: palette.textSecondary, fontSize: 12),
            ),
            const SizedBox(height: 16),
            FilledButton(onPressed: onRetry, child: const Text('Thu lai')),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<WorldMapSnapshot> worldMapAsync = ref.watch(
      worldMapControllerProvider,
    );
    final AsyncValue<ProfileSnapshot> profileAsync = ref.watch(
      profileControllerProvider,
    );
    final User? user = AuthService.currentUser;
    final palette = context.palette;
    return Scaffold(
      backgroundColor: palette.background,
      appBar: AppBar(
        toolbarHeight: 0,
        backgroundColor: palette.background,
        elevation: 0,
      ),
      body: SafeArea(
        child: worldMapAsync.when(
          loading: _buildLoadingState,
          error: (error, _) => _buildErrorState(
            title: 'Khong tai duoc du lieu Home.',
            error: error,
            onRetry: () {
              ref.read(worldMapControllerProvider.notifier).reload();
              ref.read(profileControllerProvider.notifier).reload();
            },
          ),
          data: (worldSnapshot) {
            return profileAsync.when(
              loading: _buildLoadingState,
              error: (error, _) => _buildErrorState(
                title: 'Khong tai duoc Profile.',
                error: error,
                onRetry: () {
                  ref.read(worldMapControllerProvider.notifier).reload();
                  ref.read(profileControllerProvider.notifier).reload();
                },
              ),
              data: (profileSnapshot) {
                final bool canSetPassword =
                    !_passwordWasSetInSession &&
                    AuthService.canSetPassword(user);
                final String? avatarEmoji = AuthService.avatarEmojiOf(user);
                final String? selectedWorldId = _resolveSelectedWorldId(
                  worldSnapshot,
                );
                final List<_WorldCardData> worldCards = _buildHomeWorldCards(
                  worldSnapshot,
                  profileSnapshot.profile.level,
                  selectedWorldId,
                );

                return IndexedStack(
                  index: _selectedNavIndex,
                  children: [
                    // Tab 0: Worlds (Home)
                    SingleChildScrollView(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildHomeTopRow(
                              context: context,
                              displayName: widget.displayName,
                              now: _now,
                              avatarEmoji: avatarEmoji,
                              streakDays: profileSnapshot.profile.streakDays,
                              level: profileSnapshot.profile.level,
                              coins: profileSnapshot.profile.coins,
                              gems: profileSnapshot.profile.gems,
                              onProfile: () {
                                setState(() => _selectedNavIndex = 2);
                              },
                              onLogout: () => _signOut(context),
                              onNavTap: (index) {
                                setState(() => _selectedNavIndex = index);
                              },
                            ),
                            const SizedBox(height: 16),
                            _buildHomePasswordPrompt(
                              context: context,
                              user: canSetPassword ? user : null,
                              onSetPassword: user == null
                                  ? null
                                  : () => _openSetPassword(user),
                            ),
                            const SizedBox(height: 20),
                            _buildHomeWorldsSection(
                              context: context,
                              worlds: worldCards,
                              onSeeAll: _scrollToWorldMap,
                              onWorldSelected: (worldId) {
                                setState(() {
                                  _selectedWorldId = worldId;
                                });
                                WidgetsBinding.instance.addPostFrameCallback(
                                  (_) => _scrollToWorldMap(),
                                );
                              },
                            ),
                            const SizedBox(height: 20),
                            KeyedSubtree(
                              key: _worldMapKey,
                              child: _buildEmbeddedWorldMapSection(
                                context: context,
                                selectedWorldId: selectedWorldId,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Tab 1: Speed Run
                    WordQuestSpeedRunIntroScreen(
                      displayName: widget.displayName,
                    ),
                    // Tab 2: Profile
                    const WordQuestProfileScreen(),
                    // Tab 3: Settings
                    const SettingsScreen(),
                  ],
                );
              },
            );
          },
        ),
      ),
      bottomNavigationBar: _buildHomeBottomNavigationBar(
        context: context,
        selectedIndex: _selectedNavIndex,
        onDestinationSelected: (index) {
          setState(() {
            _selectedNavIndex = index;
          });
        },
      ),
    );
  }
}
