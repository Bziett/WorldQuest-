import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wordquest/core/services/notification_service.dart';
import 'package:wordquest/core/theme/app_theme.dart';
import 'package:wordquest/core/theme/theme_mode_controller.dart';
import 'package:wordquest/features/auth/data/services/auth_service.dart';
import 'package:wordquest/features/auth/presentation/welcome_screen.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  NotificationPreference _notificationPreference =
      NotificationPreference.defaultValue;
  bool _soundEffects = true;
  String _learningLanguage = 'English (US)';

  @override
  void initState() {
    super.initState();
    _loadNotificationPreference();
  }

  Future<void> _loadNotificationPreference() async {
    final preference = await NotificationService.loadPreference();
    if (!mounted) {
      return;
    }

    setState(() => _notificationPreference = preference);
  }

  Future<void> _handleSignOut(BuildContext context) async {
    final navigator = Navigator.of(context);

    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        title: const Text('Sign Out'),
        content: const Text('Are you sure you want to sign out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) {
      return;
    }

    await AuthService.signOut();

    if (mounted) {
      navigator.pushAndRemoveUntil(
        MaterialPageRoute<void>(builder: (_) => const WelcomeScreen()),
        (Route<dynamic> route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;
    final ThemeMode themeMode = ref.watch(themeModeControllerProvider);
    final String themeLabel = themeMode == ThemeMode.light ? 'Light' : 'Dark';

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: theme.appBarTheme.backgroundColor,
        elevation: 0,
        title: const Text('Settings'),
        titleTextStyle: TextStyle(
          color: colorScheme.onSurface,
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildPreferencesHeader(),
            const SizedBox(height: 16),
            _buildSettingsCard(themeLabel),
            const SizedBox(height: 16),
            _buildSignOutButton(context),
          ],
        ),
      ),
    );
  }

  Widget _buildPreferencesHeader() {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Preferences',
          style: TextStyle(
            color: colorScheme.outline,
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Settings',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
        ),
      ],
    );
  }

  Widget _buildSettingsCard(String themeLabel) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colorScheme.outline.withValues(alpha: 0.2)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 3,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildSettingRow(
            icon: Icons.notifications_outlined,
            title: 'Notifications',
            value: _notificationPreference.label,
            onTap: () => _showNotificationPicker(),
          ),
          _buildDivider(),
          _buildSettingRow(
            icon: Icons.volume_up_outlined,
            title: 'Sound effects',
            value: _soundEffects ? 'On' : 'Off',
            onTap: () {
              setState(() => _soundEffects = !_soundEffects);
            },
          ),
          _buildDivider(),
          _buildSettingRow(
            icon: Icons.language_outlined,
            title: 'Learning language',
            value: _learningLanguage,
            onTap: () => _showLanguagePicker(),
          ),
          _buildDivider(),
          _buildSettingRow(
            icon: Icons.palette_outlined,
            title: 'Theme',
            value: themeLabel,
            onTap: () => _showThemePicker(),
          ),
          _buildDivider(),
          _buildSettingRow(
            icon: Icons.help_outline_rounded,
            title: 'Help & feedback',
            value: '',
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Help & feedback se duoc noi sau.'),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSettingRow({
    required IconData icon,
    required String title,
    required String value,
    required VoidCallback onTap,
  }) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: colorScheme.primary.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, size: 20, color: colorScheme.primary),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  color: colorScheme.onSurface,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (value.isNotEmpty)
              Text(
                value,
                style: TextStyle(
                  color: colorScheme.outline,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildDivider() {
    final Color outline = Theme.of(context).colorScheme.outline;
    return Container(height: 1, color: outline.withValues(alpha: 0.18));
  }

  Widget _buildSignOutButton(BuildContext context) {
    final palette = context.palette;
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: () => _handleSignOut(context),
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 14),
          side: BorderSide(color: palette.dangerSoft),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          backgroundColor: Theme.of(context).colorScheme.surface,
        ),
        icon: Icon(Icons.logout_rounded, color: palette.danger),
        label: Text(
          'Sign out',
          style: TextStyle(
            color: palette.danger,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  void _showNotificationPicker() {
    showModalBottomSheet<void>(
      context: context,
      builder: (BuildContext ctx) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Notification Time'),
            const SizedBox(height: 16),
            ListTile(
              title: const Text('Disabled'),
              onTap: () async {
                Navigator.pop(ctx);
                await NotificationService.disableDailyReminder();
                if (!mounted) {
                  return;
                }

                setState(() {
                  _notificationPreference = NotificationPreference(
                    enabled: false,
                    hour: _notificationPreference.hour,
                    minute: _notificationPreference.minute,
                  );
                });
              },
            ),
            ListTile(
              title: Text(
                _notificationPreference.enabled
                    ? 'Change time'
                    : 'Enable and choose time',
              ),
              subtitle: Text(_notificationPreference.label),
              onTap: () async {
                Navigator.pop(ctx);
                await _pickNotificationTime();
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickNotificationTime() async {
    final pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: _notificationPreference.hour,
        minute: _notificationPreference.minute,
      ),
    );

    if (pickedTime == null || !mounted) {
      return;
    }

    final scheduled = await NotificationService.scheduleDailyReminder(
      pickedTime.hour,
      pickedTime.minute,
    );

    if (!mounted) {
      return;
    }

    if (!scheduled) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Notification and exact alarm permissions are required.',
          ),
        ),
      );
      return;
    }

    setState(() {
      _notificationPreference = NotificationPreference(
        enabled: true,
        hour: pickedTime.hour,
        minute: pickedTime.minute,
      );
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Daily notification set for ${_notificationPreference.label}.',
        ),
      ),
    );
  }

  void _showLanguagePicker() {
    showModalBottomSheet<void>(
      context: context,
      builder: (BuildContext ctx) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Learning Language'),
            const SizedBox(height: 16),
            ListTile(
              title: const Text('English (US)'),
              onTap: () {
                setState(() => _learningLanguage = 'English (US)');
                Navigator.pop(ctx);
              },
            ),
            ListTile(
              title: const Text('English (UK)'),
              onTap: () {
                setState(() => _learningLanguage = 'English (UK)');
                Navigator.pop(ctx);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showThemePicker() {
    showModalBottomSheet<void>(
      context: context,
      builder: (BuildContext ctx) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Theme'),
            const SizedBox(height: 16),
            ListTile(
              title: const Text('Light'),
              onTap: () {
                ref
                    .read(themeModeControllerProvider.notifier)
                    .setThemeMode(ThemeMode.light);
                Navigator.pop(ctx);
              },
            ),
            ListTile(
              title: const Text('Dark'),
              onTap: () {
                ref
                    .read(themeModeControllerProvider.notifier)
                    .setThemeMode(ThemeMode.dark);
                Navigator.pop(ctx);
              },
            ),
          ],
        ),
      ),
    );
  }
}
