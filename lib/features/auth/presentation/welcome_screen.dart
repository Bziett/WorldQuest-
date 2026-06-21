import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [colorScheme.surfaceContainerLow, colorScheme.surface],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Spacer(),
                Icon(
                  Icons.auto_awesome, // Using a magical icon for WordQuest
                  color: colorScheme.primary,
                  size: 80,
                ).animate()
                 .scale(duration: 800.ms, curve: Curves.easeOutBack)
                 .shimmer(duration: 2000.ms, delay: 800.ms, color: Colors.white),
                const SizedBox(height: 24),
                Text(
                  'WordQuest',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: colorScheme.onSurface,
                    fontSize: 40,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.5,
                  ),
                ).animate()
                 .fadeIn(duration: 600.ms, delay: 200.ms)
                 .slideY(begin: 0.2, end: 0, duration: 600.ms, curve: Curves.easeOut),
                const SizedBox(height: 12),
                Text(
                  'Học tiếng Anh như một trò\nchơi phiêu lưu chân thực.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: colorScheme.onSurfaceVariant, fontSize: 16, height: 1.5),
                ).animate()
                 .fadeIn(duration: 600.ms, delay: 400.ms)
                 .slideY(begin: 0.2, end: 0, duration: 600.ms, curve: Curves.easeOut),
                const Spacer(),
                FilledButton(
                  onPressed: () {
                    // For getting started, we can allow logging in anonymously
                    // But if they want an account, maybe sign-up?
                    // Let's redirect them to sign-up for now.
                    context.push('/sign-up');
                  },
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    backgroundColor: colorScheme.primary,
                    elevation: 8,
                    shadowColor: colorScheme.primary.withValues(alpha: 0.5),
                  ),
                  child: const Text('BẮT ĐẦU NGAY', style: TextStyle(fontSize: 16, letterSpacing: 1.2)),
                ).animate()
                 .fadeIn(duration: 600.ms, delay: 600.ms)
                 .slideY(begin: 0.2, end: 0, duration: 600.ms, curve: Curves.easeOut),
                const SizedBox(height: 16),
                OutlinedButton(
                  onPressed: () {
                    context.push('/sign-in');
                  },
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    side: BorderSide(color: colorScheme.primary.withValues(alpha: 0.3), width: 1.5),
                  ),
                  child: const Text('TÔI ĐÃ CÓ TÀI KHOẢN', style: TextStyle(fontSize: 16)),
                ).animate()
                 .fadeIn(duration: 600.ms, delay: 700.ms)
                 .slideY(begin: 0.2, end: 0, duration: 600.ms, curve: Curves.easeOut),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
