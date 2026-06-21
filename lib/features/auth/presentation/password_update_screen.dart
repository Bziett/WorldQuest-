import 'package:flutter/material.dart';

import 'package:wordquest/core/utils/app_feedback.dart';
import 'package:wordquest/features/auth/data/services/auth_service.dart';

enum PasswordUpdateMode { setForCurrentAccount, recovery }

class PasswordUpdateScreen extends StatefulWidget {
  const PasswordUpdateScreen.setForCurrentAccount({
    super.key,
    required this.email,
  })  : mode = PasswordUpdateMode.setForCurrentAccount,
        onCompleted = null;

  const PasswordUpdateScreen.recovery({
    super.key,
    required this.onCompleted,
  })  : mode = PasswordUpdateMode.recovery,
        email = null;

  final PasswordUpdateMode mode;
  final String? email;
  final VoidCallback? onCompleted;

  @override
  State<PasswordUpdateScreen> createState() => _PasswordUpdateScreenState();
}

class _PasswordUpdateScreenState extends State<PasswordUpdateScreen> {
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmController = TextEditingController();
  bool _isSubmitting = false;

  bool get _isRecoveryMode => widget.mode == PasswordUpdateMode.recovery;

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final String password = _passwordController.text;
    final String confirmPassword = _confirmController.text;

    if (password.length < 6) {
      AppFeedback.showNotice(context, 'Mat khau toi thieu 6 ky tu.');
      return;
    }

    if (password != confirmPassword) {
      AppFeedback.showNotice(context, 'Xac nhan mat khau khong khop.');
      return;
    }

    if (_isSubmitting) {
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      if (_isRecoveryMode) {
        await AuthService.resetPasswordForCurrentUser(newPassword: password);
      } else {
        await AuthService.setPasswordForCurrentUser(newPassword: password);
      }

      if (!mounted) {
        return;
      }

      AppFeedback.showNotice(
        context,
        _isRecoveryMode
            ? 'Dat lai mat khau thanh cong.'
            : 'Da dat mat khau. Ban co the dang nhap bang email tu lan sau.',
        duration: const Duration(milliseconds: 2400),
      );

      if (_isRecoveryMode) {
        widget.onCompleted?.call();
      } else {
        Navigator.pop(context, true);
      }
    } on Object catch (error) {
      if (!mounted) {
        return;
      }
      AppFeedback.showNotice(
        context,
        _isRecoveryMode
            ? 'Dat lai mat khau that bai: $error'
            : 'Dat mat khau that bai: $error',
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final String title = _isRecoveryMode ? 'Dat lai mat khau' : 'Dat mat khau';
    final String description = _isRecoveryMode
        ? 'Link xac minh hop le. Hay dat mat khau moi de tiep tuc.'
        : 'Dat mat khau de lan sau ban co the dang nhap bang Email/Password.';
    final String submitLabel = _isRecoveryMode ? 'Cap nhat mat khau' : 'Luu mat khau';

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!_isRecoveryMode) ...[
              Text('Tai khoan: ${widget.email}'),
              const SizedBox(height: 8),
            ],
            Text(description),
            const SizedBox(height: 16),
            TextField(
              controller: _passwordController,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Mat khau moi',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _confirmController,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Xac nhan mat khau moi',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _isSubmitting ? null : _submit,
              child: _isSubmitting
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(submitLabel),
            ),
          ],
        ),
      ),
    );
  }
}