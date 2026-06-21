import 'package:flutter/material.dart';

import 'package:wordquest/core/theme/app_theme.dart';
import 'onboarding_shared.dart';
import 'step3_ready_screen.dart';

class OnboardingStep2Screen extends StatefulWidget {
  const OnboardingStep2Screen({
    super.key,
    required this.name,
    required this.avatar,
    required this.completeCurrentAccount,
  });

  final String name;
  final String avatar;
  final bool completeCurrentAccount;

  @override
  State<OnboardingStep2Screen> createState() => _OnboardingStep2ScreenState();
}

class _OnboardingStep2ScreenState extends State<OnboardingStep2Screen> {
  int _selectedClass = 0;

  static const List<Map<String, dynamic>> _classes = [
    {
      'emoji': '🗺️',
      'name': 'Nhà Thám Hiểm',
      'tag': 'Explorer',
      'tagColor': AppColors.primary,
      'tagBg': Color(0x2400B7D6),
      'gradient': [AppColors.primary, AppColors.primaryStrong],
      'desc': 'Học rộng, khám phá nhiều chủ đề. Bonus XP khi mở world mới.',
    },
    {
      'emoji': '⚡',
      'name': 'Chiến Binh Tốc Độ',
      'tag': 'Sprinter',
      'tagColor': Color.fromARGB(255, 243, 63, 23),
      'tagBg': Color(0x2474E9FF),
      'gradient': [Color.fromARGB(255, 255, 85, 119), Color.fromARGB(255, 255, 36, 102)],
      'desc': 'Trả lời nhanh, nhận thêm combo. Bonus trong Speed Run.',
    },
    {
      'emoji': '🧠',
      'name': 'Chiến Lược Gia',
      'tag': 'Strategist',
      'tagColor': AppColors.limeAccent,
      'tagBg': Color(0x24A3E635),
      'gradient': [AppColors.limeAccent, Color(0xFF3B9E1F)],
      'desc': 'Suy nghĩ chín chắn. Bonus điểm trong Boss Challenge.',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return OnboardingScaffold(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const StepHeader(step: 2),
            const SizedBox(height: 24),
            const Text(
              'MÙA GIẢI MỚI ĐÃ BẮT ĐẦU',
              textAlign: TextAlign.center,
              style: AppTextStyles.sectionTag,
            ),
            const SizedBox(height: 8),
            const Text(
              'Chọn Lớp Chiến Binh',
              textAlign: TextAlign.center,
              style: AppTextStyles.screenTitle,
            ),
            const SizedBox(height: 6),
            const Text(
              'Mỗi lớp có thế mạnh riêng. Chọn phong cách của bạn!',
              textAlign: TextAlign.center,
              style: AppTextStyles.bodySmall,
            ),
            const SizedBox(height: 24),
            Expanded(
              child: ListView.separated(
                physics: const BouncingScrollPhysics(),
                itemCount: _classes.length,
                separatorBuilder: (context, index) => const SizedBox(height: 12),
                itemBuilder: (context, index) => _buildClassCard(index),
              ),
            ),
            const SizedBox(height: 16),
            OnboardingUi.buildNextButton(
              label: 'Tiếp Theo',
              onPressed: () {
                Navigator.push(
                  context,
                  OnboardingUi.slide(
                    OnboardingStep3Screen(
                      name: widget.name,
                      avatar: widget.avatar,
                      warriorClass: _classes[_selectedClass]['name'] as String,
                      completeCurrentAccount: widget.completeCurrentAccount,
                    ),
                  ),
                );
              },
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

  Widget _buildClassCard(int index) {
    final bool isSelected = index == _selectedClass;
    final Map<String, dynamic> cls = _classes[index];
    final List<Color> grad = (cls['gradient'] as List).cast<Color>();

    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => setState(() => _selectedClass = index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.all(17),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.surfaceSoft.withValues(alpha: 0.95)
              : AppColors.surface.withValues(alpha: 0.75),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? grad[0] : Colors.white.withValues(alpha: 0.08),
            width: 1.1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: grad[0].withValues(alpha: 0.25),
                    blurRadius: 20,
                  ),
                ]
              : null,
        ),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: grad,
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                ),
                borderRadius: BorderRadius.circular(14),
              ),
              alignment: Alignment.center,
              child: Text(
                cls['emoji'] as String,
                style: AppTextStyles.classEmoji,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          cls['name'] as String,
                          style: AppTextStyles.cardTitle,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: cls['tagBg'] as Color,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          cls['tag'] as String,
                          style: AppTextStyles.tag.copyWith(
                            color: cls['tagColor'] as Color,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    cls['desc'] as String,
                    style: AppTextStyles.cardSubtitle,
                  ),
                ],
              ),
            ),
            if (isSelected)
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: grad),
                  borderRadius: BorderRadius.circular(12),
                ),
                alignment: Alignment.center,
                child: const Icon(Icons.check, color: Colors.white, size: 14),
              ),
          ],
        ),
      ),
    );
  }
}
