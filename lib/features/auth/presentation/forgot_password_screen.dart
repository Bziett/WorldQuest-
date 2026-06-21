import 'dart:async';

import 'package:flutter/material.dart';

import 'package:wordquest/core/utils/app_feedback.dart';
import 'package:wordquest/features/auth/data/services/auth_service.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final TextEditingController _emailController = TextEditingController();
  static const int _resendCooldownSeconds = 90;

  Timer? _cooldownTimer;
  bool _isSubmitting = false;
  int _cooldownSeconds = 0;

  @override
  void dispose() {
    _cooldownTimer?.cancel();
    _emailController.dispose();
    super.dispose();
  }

  void _startCooldown() {
    _cooldownTimer?.cancel();

    setState(() {
      _cooldownSeconds = _resendCooldownSeconds;
    });

    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (Timer timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }

      if (_cooldownSeconds <= 1) {
        timer.cancel();
        setState(() {
          _cooldownSeconds = 0;
        });
        return;
      }

      setState(() {
        _cooldownSeconds -= 1;
      });
    });
  }

  Future<void> _submitEmail() async {
    final String email = _emailController.text.trim();
    if (email.isEmpty || !email.contains('@')) {
      AppFeedback.showNotice(context, 'Vui long nhap email hop le.');
      return;
    }

    if (_isSubmitting) {
      return;
    }

    if (_cooldownSeconds > 0) {
      AppFeedback.showNotice(
        context,
        'Vui long cho $_cooldownSeconds giay truoc khi gui lai.',
      );
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      await AuthService.sendPasswordResetEmail(email: email);
      if (!mounted) {
        return;
      }
      AppFeedback.showNotice(
        context,
        'Da gui email dat lai mat khau. Vui long kiem tra hop thu.',
        duration: const Duration(milliseconds: 2500),
      );
      _startCooldown();
      Navigator.pop(context);
    } on Object catch (error) {
      if (!mounted) {
        return;
      }

      final String rawError = error.toString().toLowerCase();
      if (rawError.contains('over_email_send_rate_limit') ||
          rawError.contains('rate limit')) {
        AppFeedback.showNotice(
          context,
          'Ban vua gui email reset. Vui long cho 60-120 giay roi thu lai.',
          duration: const Duration(milliseconds: 2600),
        );
        _startCooldown();
        return;
      }

      AppFeedback.showNotice(context, 'Khong gui duoc email: $error');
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
    return Scaffold(
      appBar: AppBar(title: const Text('Quen mat khau')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('Nhap email de nhan link dat lai mat khau.'),
              const SizedBox(height: 16),
              TextField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _isSubmitting || _cooldownSeconds > 0
                    ? null
                    : _submitEmail,
                child: _isSubmitting
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(
                        _cooldownSeconds > 0
                            ? 'Gui lai sau ${_cooldownSeconds}s'
                            : 'Gui email dat lai mat khau',
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
