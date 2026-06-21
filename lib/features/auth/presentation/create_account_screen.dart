import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:wordquest/core/utils/app_feedback.dart';
import 'package:wordquest/features/auth/data/services/auth_service.dart';

class CreateAccountScreen extends StatefulWidget {
  const CreateAccountScreen({super.key});

  @override
  State<CreateAccountScreen> createState() => _CreateAccountScreenState();
}

class _CreateAccountScreenState extends State<CreateAccountScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _signUpWithGoogle() async {
    if (_isSubmitting) return;
    setState(() => _isSubmitting = true);

    try {
      final bool launched = await AuthService.signInWithGoogle();
      if (!mounted) return;
      if (!launched) {
        AppFeedback.showNotice(
          context,
          'Không mở được trang Google. Kiểm tra internet hoặc cấu hình redirect URL trong Supabase.',
        );
      }
    } on AuthException catch (error) {
      if (!mounted) return;

      final String lower = error.message.toLowerCase();
      String message = 'Lỗi đăng nhập Google: ${error.message}';

      if (lower.contains('provider is not enabled')) {
        message = 'Google Provider chưa bật trong Supabase Auth > Providers.';
      } else if (lower.contains('redirect') || lower.contains('callback')) {
        message =
            'Redirect URL chưa đúng. Hãy thêm wordquest://auth-callback vào Supabase Auth > URL Configuration.';
      } else if (lower.contains('cancel')) {
        message = 'Bạn đã hủy đăng nhập Google.';
      }

      AppFeedback.showNotice(context, message);
    } on StateError catch (error) {
      if (!mounted) return;
      AppFeedback.showNotice(context, 'Cấu hình Supabase chưa đúng: ${error.message}');
    } on Object catch (error) {
      if (!mounted) return;
      AppFeedback.showNotice(context, 'Tiếp tục bằng Google thất bại: $error');
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Future<void> _signUpWithEmail() async {
    final String email = _emailController.text.trim();
    final String password = _passwordController.text;

    if (email.isEmpty || !email.contains('@')) {
      AppFeedback.showNotice(context, 'Vui lòng nhập email hợp lệ.');
      return;
    }

    if (password.length < 6) {
      AppFeedback.showNotice(context, 'Mật khẩu tối thiểu 6 ký tự.');
      return;
    }

    if (_isSubmitting) return;
    setState(() => _isSubmitting = true);

    try {
      final response = await AuthService.signUpWithEmail(
        email: email,
        password: password,
        additionalMetadata: <String, dynamic>{
          'onboarding_completed': false,
        },
      );

      if (!mounted) return;
      
      if (response.session == null) {
        AppFeedback.showNotice(
          context,
          'Tài khoản đã được tạo! Vui lòng kiểm tra hộp thư đến (hoặc thư rác) để xác nhận email trước khi đăng nhập.',
          duration: const Duration(seconds: 5),
        );
        context.go('/sign-in');
        return;
      }
    } on AuthException catch (error) {
      if (!mounted) return;

      String message = 'Tạo tài khoản thất bại: ${error.message}';

      // Handle common Supabase auth errors
      if (error.message.contains('already registered') || error.code == 'user_already_exists') {
        message = 'Email này đã được đăng ký. Vui lòng đăng nhập hoặc dùng email khác.';
      } else if (error.message.contains('Email address is invalid')) {
        message = 'Địa chỉ email không hợp lệ.';
      } else if (error.statusCode == '429') {
        message = 'Bạn đang thao tác quá nhanh. Vui lòng thử lại sau vài phút.';
      }

      AppFeedback.showNotice(context, message);
    } on Object catch (error) {
      if (!mounted) return;
      AppFeedback.showNotice(context, 'Đã có lỗi xảy ra: $error');
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tạo tài khoản'),
        leading: BackButton(onPressed: () => context.pop()),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Icon(Icons.person_add_alt_1_rounded, size: 64, color: colorScheme.primary)
                .animate()
                .scale(duration: 400.ms, curve: Curves.easeOutBack),
            const SizedBox(height: 16),
            Text(
              'Tạo Hồ Sơ Chiến Binh',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: colorScheme.onSurface,
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ).animate().fadeIn(duration: 500.ms).slideY(begin: 0.1),
            const SizedBox(height: 8),
            Text(
              'Gia nhập thế giới WordQuest và chinh phục tiếng Anh!',
              textAlign: TextAlign.center,
              style: TextStyle(color: colorScheme.onSurfaceVariant, fontSize: 16),
            ).animate().fadeIn(duration: 600.ms).slideY(begin: 0.1),
            const SizedBox(height: 48),

            Container(
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: colorScheme.outlineVariant),
              ),
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  TextField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    style: TextStyle(color: colorScheme.onSurface),
                    decoration: InputDecoration(
                      labelText: 'Email',
                      prefixIcon: Icon(Icons.email_outlined, color: colorScheme.onSurfaceVariant),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _passwordController,
                    obscureText: true,
                    style: TextStyle(color: colorScheme.onSurface),
                    decoration: InputDecoration(
                      labelText: 'Mật khẩu (tối thiểu 6 ký tự)',
                      prefixIcon: Icon(Icons.lock_outline, color: colorScheme.onSurfaceVariant),
                    ),
                  ),
                ],
              ),
            ).animate().fadeIn(duration: 700.ms).slideY(begin: 0.1),

            const SizedBox(height: 32),
            FilledButton(
              onPressed: _isSubmitting ? null : _signUpWithEmail,
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: _isSubmitting
                  ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                    )
                  : const Text('TẠO TÀI KHOẢN', style: TextStyle(fontSize: 16, letterSpacing: 1.2)),
            ).animate().fadeIn(duration: 800.ms).slideY(begin: 0.1),

            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: _isSubmitting ? null : _signUpWithGoogle,
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              icon: const Icon(Icons.g_mobiledata, size: 28),
              label: const Text('Tiếp tục với Google', style: TextStyle(fontSize: 16)),
            ).animate().fadeIn(duration: 900.ms).slideY(begin: 0.1),
            
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('Đã có tài khoản? ', style: TextStyle(color: colorScheme.onSurfaceVariant)),
                GestureDetector(
                  onTap: () => context.go('/sign-in'),
                  child: Text(
                    'Đăng nhập ngay',
                    style: TextStyle(color: colorScheme.primary, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ).animate().fadeIn(duration: 1000.ms).slideY(begin: 0.1),
          ],
        ),
      ),
    );
  }
}
