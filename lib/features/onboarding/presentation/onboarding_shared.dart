import 'package:flutter/material.dart';

import 'package:wordquest/core/theme/app_theme.dart';

class AppTextStyles {
  const AppTextStyles._();

  static const TextStyle stepLabel = TextStyle(
    color: AppColors.textMuted,
    fontSize: 12,
    fontWeight: FontWeight.w400,
    height: 1.5,
  );

  static const TextStyle sectionTag = TextStyle(
    color: AppColors.primary,
    fontSize: 13,
    fontWeight: FontWeight.w600,
    height: 1.5,
    letterSpacing: 2,
  );

  static const TextStyle heroTitle = TextStyle(
    color: AppColors.textPrimary,
    fontSize: 28,
    fontWeight: FontWeight.w800,
    height: 1.3,
  );

  static const TextStyle heroTitle2 = TextStyle(
    color: AppColors.textPrimary,
    fontSize: 24,
    fontWeight: FontWeight.w800,
    height: 1.3,
  );

  static const TextStyle screenTitle = TextStyle(
    color: AppColors.textPrimary,
    fontSize: 22,
    fontWeight: FontWeight.w800,
    height: 1.3,
  );

  static const TextStyle bodySmall = TextStyle(
    color: AppColors.textMuted,
    fontSize: 13,
    fontWeight: FontWeight.w400,
    height: 1.5,
  );

  static const TextStyle bodyMedium = TextStyle(
    color: AppColors.textMuted,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 1.5,
  );

  static const TextStyle sectionLabel = TextStyle(
    color: AppColors.textMuted,
    fontSize: 13,
    fontWeight: FontWeight.w500,
    height: 1.5,
  );

  static const TextStyle cardTitle = TextStyle(
    color: AppColors.textPrimary,
    fontSize: 16,
    fontWeight: FontWeight.w700,
    height: 1.4,
  );

  static const TextStyle cardSubtitle = TextStyle(
    color: AppColors.textMuted,
    fontSize: 13,
    fontWeight: FontWeight.w400,
    height: 1.4,
  );

  static const TextStyle tag = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w600,
    height: 1.4,
  );

  static const TextStyle fieldHint = TextStyle(
    color: AppColors.textMuted,
    fontSize: 16,
    fontWeight: FontWeight.w400,
  );

  static const TextStyle buttonPrimary = TextStyle(
    color: AppColors.textPrimary,
    fontSize: 16,
    fontWeight: FontWeight.w700,
    height: 1.5,
  );

  static const TextStyle buttonSecondary = TextStyle(
    color: AppColors.textMuted,
    fontSize: 13,
    fontWeight: FontWeight.w500,
    height: 1.5,
  );

  static const TextStyle summaryLabel = TextStyle(
    color: AppColors.textMuted,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 1.4,
  );

  static const TextStyle summaryValue = TextStyle(
    color: AppColors.primary,
    fontSize: 14,
    fontWeight: FontWeight.w600,
    height: 1.4,
  );

  static const TextStyle avatar = TextStyle(fontSize: 24, height: 1.2);
  static const TextStyle heroAvatar = TextStyle(fontSize: 72, height: 1.1);
  static const TextStyle skillEmoji = TextStyle(fontSize: 32, height: 1.1);
  static const TextStyle classEmoji = TextStyle(fontSize: 26, height: 1.1);
  static const TextStyle dragonEmoji = TextStyle(fontSize: 80, height: 1.1);

  static const TextStyle skillTileTitle = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w700,
    height: 1.3,
  );

  static const TextStyle skillTileBody = TextStyle(
    color: AppColors.textMuted,
    fontSize: 11,
    fontWeight: FontWeight.w400,
    height: 1.3,
  );
}

class StepHeader extends StatelessWidget {
  const StepHeader({super.key, required this.step});

  final int step;
  static const int _totalSteps = 3;

  @override
  Widget build(BuildContext context) {
    final int safeStep = step.clamp(1, _totalSteps);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: List.generate(_totalSteps, (i) {
            final bool done = i < safeStep;
            return Expanded(
              child: Container(
                margin: EdgeInsets.only(left: i == 0 ? 0 : 4),
                height: 4,
                decoration: BoxDecoration(
                  color: done
                      ? AppColors.primary
                      : Colors.white.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(4),
                  boxShadow: done
                      ? const [
                          BoxShadow(
                            color: Color(0x9900B7D6),
                            blurRadius: 8,
                          ),
                        ]
                      : null,
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 8),
        Text('BƯỚC $safeStep/$_totalSteps', style: AppTextStyles.stepLabel),
      ],
    );
  }
}

class OnboardingScaffold extends StatelessWidget {
  const OnboardingScaffold({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.backgroundTop, AppColors.background],
          ),
        ),
        child: SafeArea(child: child),
      ),
    );
  }
}

class OnboardingUi {
  const OnboardingUi._();

  static Widget buildNextButton({
    required String label,
    required VoidCallback onPressed,
    bool isGreen = false,
  }) {
    final List<Color> gradColors = isGreen
      ? const [AppColors.limeAccent, Color(0xFF3B9E1F)]
      : const [AppColors.primary, AppColors.primaryStrong];
    final Color glowColor = isGreen
      ? const Color(0x66A3E635)
      : const Color(0x6600B7D6);

    return SizedBox(
      height: 56,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: gradColors),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: glowColor,
              blurRadius: 20,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          onPressed: onPressed,
          child: Text(label, style: AppTextStyles.buttonPrimary),
        ),
      ),
    );
  }

  static Widget buildBackButton({required VoidCallback onPressed}) {
    return TextButton(
      onPressed: onPressed,
      child: const Text('Quay lại', style: AppTextStyles.buttonSecondary),
    );
  }

  static Route<void> slide(Widget page) {
    return PageRouteBuilder<void>(
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return SlideTransition(
          position: Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero)
              .animate(
                CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
              ),
          child: child,
        );
      },
    );
  }
}
