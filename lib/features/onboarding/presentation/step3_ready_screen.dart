import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:wordquest/core/utils/app_feedback.dart';
import 'package:wordquest/features/auth/data/services/auth_service.dart';
import 'package:wordquest/core/theme/app_theme.dart';
import 'onboarding_shared.dart';

class OnboardingStep3Screen extends StatefulWidget {
  const OnboardingStep3Screen({
    super.key,
    required this.name,
    required this.avatar,
    required this.warriorClass,
    required this.completeCurrentAccount,
  });

  final String name;
  final String avatar;
  final String warriorClass;
  final bool completeCurrentAccount;

  @override
  State<OnboardingStep3Screen> createState() => _OnboardingStep3ScreenState();
}

class _OnboardingStep3ScreenState extends State<OnboardingStep3Screen> {
  bool _isSubmitting = false;

  Future<void> _completeForCurrentAccount() async {
    if (_isSubmitting) {
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      await AuthService.completeCurrentUserOnboarding(
        displayName: widget.name,
        avatarEmoji: widget.avatar,
        warriorClass: widget.warriorClass,
      );

      if (!mounted) {
        return;
      }

      AppFeedback.showNotice(
        context,
        'Ho so da hoan tat. Chao mung ban den WordQuest!',
        duration: const Duration(milliseconds: 2500),
      );
      if (mounted) {
        // Fallback context.go, but redirect will likely hit first
        context.go('/home');
      }
    } on Object catch (error) {
      if (!mounted) {
        return;
      }
      AppFeedback.showNotice(context, 'Khong luu duoc ho so: $error');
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
    return OnboardingScaffold(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const StepHeader(step: 4),
            const Spacer(),
            const Center(child: Text('🐉', style: AppTextStyles.dragonEmoji)),
            const SizedBox(height: 32),
            const Text(
              'Sẵn Sàng Chiến Đấu,\nChiến Binh!',
              textAlign: TextAlign.center,
              style: AppTextStyles.heroTitle2,
            ),
            const SizedBox(height: 12),
            const Text(
              'Hành trình chinh phục tiếng Anh của bạn bắt đầu ngay bây giờ',
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyMedium,
            ),
            const SizedBox(height: 32),
            _summaryCard('Chiến binh', widget.name),
            const SizedBox(height: 10),
            _summaryCard('Lớp chiến binh', widget.warriorClass),
            const SizedBox(height: 10),
            _summaryCard('Phần thưởng khởi đầu', '500 XP + 50 💎'),
            const Spacer(),
            OnboardingUi.buildNextButton(
              label: 'BẮT ĐẦU HÀNH TRÌNH ⚔️',
              isGreen: true,
              onPressed: _isSubmitting ? () {} : () { _completeForCurrentAccount(); },
            ),
            const SizedBox(height: 4),
            Center(
              child: OnboardingUi.buildBackButton(
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _summaryCard(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.surfaceSoft.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.18),
          width: 1.1,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: AppTextStyles.summaryLabel,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 10),
          Flexible(
            child: Text(
              value,
              style: AppTextStyles.summaryValue,
              textAlign: TextAlign.end,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
