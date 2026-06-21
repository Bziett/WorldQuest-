import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:wordquest/core/theme/app_theme.dart';
import 'package:wordquest/core/utils/app_feedback.dart';
import 'package:wordquest/features/auth/data/services/auth_service.dart';
import 'package:wordquest/features/auth/presentation/password_update_screen.dart';
import 'package:wordquest/features/auth/presentation/welcome_screen.dart';
import 'package:wordquest/shared/data/profile_providers.dart';
import 'package:wordquest/shared/models/profile_models.dart';

class WordQuestAccountSettingsScreen extends ConsumerStatefulWidget {
  const WordQuestAccountSettingsScreen({super.key, required this.profile});

  final ProfileSummary profile;

  @override
  ConsumerState<WordQuestAccountSettingsScreen> createState() =>
      _WordQuestAccountSettingsScreenState();
}

class _WordQuestAccountSettingsScreenState
    extends ConsumerState<WordQuestAccountSettingsScreen> {
  late final TextEditingController _displayNameController;
  bool _isSavingName = false;
  bool _isSigningOut = false;

  @override
  void initState() {
    super.initState();
    _displayNameController = TextEditingController(
      text: widget.profile.displayName,
    );
  }

  @override
  void dispose() {
    _displayNameController.dispose();
    super.dispose();
  }

  Future<void> _saveDisplayName() async {
    final String name = _displayNameController.text.trim();
    if (name.isEmpty) {
      AppFeedback.showNotice(context, 'Display name cannot be empty.');
      return;
    }

    if (_isSavingName) {
      return;
    }

    setState(() => _isSavingName = true);
    try {
      await AuthService.updateCurrentUserDisplayName(name);
      ref.read(profileControllerProvider.notifier).reload();
      if (!mounted) return;
      AppFeedback.showNotice(context, 'Account name updated.');
    } on Object catch (error) {
      if (!mounted) return;
      AppFeedback.showNotice(context, 'Could not update name: $error');
    } finally {
      if (mounted) {
        setState(() => _isSavingName = false);
      }
    }
  }

  Future<void> _openPasswordScreen(User user) async {
    if (user.email == null || user.email!.trim().isEmpty) {
      AppFeedback.showNotice(
        context,
        'This account has no email linked, so a password cannot be set yet.',
      );
      return;
    }

    final bool? didUpdate = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) =>
            PasswordUpdateScreen.setForCurrentAccount(email: user.email!),
      ),
    );

    if (didUpdate == true && mounted) {
      AppFeedback.showNotice(context, 'Password updated.');
    }
  }

  Future<void> _copyUserId(User? user) async {
    final String? id = user?.id;
    if (id == null || id.isEmpty) {
      AppFeedback.showNotice(context, 'No user id is available.');
      return;
    }

    await Clipboard.setData(ClipboardData(text: id));
    if (!mounted) return;
    AppFeedback.showNotice(context, 'User ID copied.');
  }

  Future<void> _signOut() async {
    if (_isSigningOut) {
      return;
    }

    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sign out'),
        content: const Text('Sign out of this WordQuest account?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Sign out'),
          ),
        ],
      ),
    );

    if (confirmed != true) {
      return;
    }

    setState(() => _isSigningOut = true);
    await AuthService.signOut();
    if (!mounted) return;

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const WelcomeScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final User? user = AuthService.currentUser;
    final Set<String> providers = AuthService.providersOf(user);
    final palette = context.palette;

    return Scaffold(
      backgroundColor: palette.background,
      appBar: AppBar(
        backgroundColor: palette.background,
        title: const Text('Account Settings'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _SettingsPanel(
            children: [
              TextField(
                controller: _displayNameController,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _saveDisplayName(),
                decoration: const InputDecoration(
                  labelText: 'Display name',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: _isSavingName ? null : _saveDisplayName,
                icon: _isSavingName
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.save_outlined),
                label: const Text('Save name'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _SettingsPanel(
            children: [
              _AccountInfoRow(
                icon: Icons.email_outlined,
                label: 'Email',
                value: user?.email ?? 'No email linked',
              ),
              const Divider(height: 24),
              _AccountInfoRow(
                icon: Icons.verified_user_outlined,
                label: 'Sign-in',
                value: providers.isEmpty ? 'Anonymous' : providers.join(', '),
              ),
              const Divider(height: 24),
              _AccountInfoRow(
                icon: Icons.badge_outlined,
                label: 'User ID',
                value: user?.id ?? 'Unavailable',
                trailing: IconButton(
                  tooltip: 'Copy user ID',
                  onPressed: () => _copyUserId(user),
                  icon: const Icon(Icons.copy_rounded, size: 18),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _SettingsPanel(
            children: [
              OutlinedButton.icon(
                onPressed: user == null
                    ? null
                    : () => _openPasswordScreen(user),
                icon: const Icon(Icons.lock_reset_outlined),
                label: const Text('Set or change password'),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: _isSigningOut ? null : _signOut,
                icon: const Icon(Icons.logout_rounded),
                label: const Text('Sign out'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: palette.danger,
                  side: BorderSide(color: palette.dangerSoft),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SettingsPanel extends StatelessWidget {
  const _SettingsPanel({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );
  }
}

class _AccountInfoRow extends StatelessWidget {
  const _AccountInfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.trailing,
  });

  final IconData icon;
  final String label;
  final String value;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Row(
      children: [
        Icon(icon, color: palette.textSecondary, size: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  color: palette.textSecondary,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: palette.textPrimary,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        if (trailing != null) ...[const SizedBox(width: 8), trailing!],
      ],
    );
  }
}
