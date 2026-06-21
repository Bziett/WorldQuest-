import 'package:flutter/material.dart';

import 'package:wordquest/core/theme/app_theme.dart';
import 'onboarding_shared.dart';
import 'step2_class_screen.dart';

class OnboardingStep1Screen extends StatefulWidget {
  const OnboardingStep1Screen({
    super.key,
    this.completeCurrentAccount = false,
    this.initialName,
    this.initialAvatar,
  });

  final bool completeCurrentAccount;
  final String? initialName;
  final String? initialAvatar;

  @override
  State<OnboardingStep1Screen> createState() => _OnboardingStep1ScreenState();
}

class _OnboardingStep1ScreenState extends State<OnboardingStep1Screen> {
  final TextEditingController _nameController = TextEditingController();

  final List<String> _avatars = [
    '🧙',
    '🦊',
    '🐉',
    '⚔️',
    '🦋',
    '🌟',
    '🔥',
    '💎',
    '🦅',
    '🐺',
  ];

  int _selectedIndex = 3;

  @override
  void initState() {
    super.initState();
    final String initialName = widget.initialName?.trim() ?? '';
    if (initialName.isNotEmpty) {
      _nameController.text = initialName;
    }

    final String initialAvatar = widget.initialAvatar?.trim() ?? '';
    if (initialAvatar.isNotEmpty) {
      final int index = _avatars.indexOf(initialAvatar);
      if (index >= 0) {
        _selectedIndex = index;
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return OnboardingScaffold(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const StepHeader(step: 1),
            const SizedBox(height: 28),
            Center(
              child: Container(
                width: 132,
                height: 132,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    colors: [Color(0x3300B7D6), Color(0x22007FB2)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  border: Border.all(
                    color: const Color(0x5500B7D6),
                    width: 1.4,
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x3300B7D6),
                      blurRadius: 24,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: Text(
                  _avatars[_selectedIndex],
                  style: AppTextStyles.heroAvatar,
                ),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Chào Mừng Đến\nWORDQUEST',
              textAlign: TextAlign.center,
              style: AppTextStyles.heroTitle,
            ),
            const SizedBox(height: 12),
            const Text(
              'Nhập vai, chinh phục tiếng Anh như một chiến binh thực thụ!',
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyMedium,
            ),
            const SizedBox(height: 28),
            const Text(
              'TÊN CHIẾN BINH CỦA BẠN',
              style: AppTextStyles.sectionLabel,
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _nameController,
              style: const TextStyle(color: AppColors.textPrimary),
              decoration: InputDecoration(
                hintText: 'Nhập tên của bạn...',
                hintStyle: AppTextStyles.fieldHint,
                filled: true,
                fillColor: AppColors.surface.withValues(alpha: 0.65),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 16,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(
                    color: Colors.white.withValues(alpha: 0.10),
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(color: AppColors.primary),
                ),
              ),
            ),
            const SizedBox(height: 24),
            const Text('CHỌN AVATAR', style: AppTextStyles.sectionLabel),
            const SizedBox(height: 10),
            Expanded(
              child: GridView.builder(
                itemCount: _avatars.length,
                physics: const BouncingScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 5,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1,
                ),
                itemBuilder: (context, index) {
                  final bool isSelected = index == _selectedIndex;
                  return InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => setState(() => _selectedIndex = index),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: isSelected
                            ? const Color(0x3300B7D6)
                            : AppColors.surface.withValues(alpha: 0.65),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected
                              ? AppColors.primary
                              : Colors.white.withValues(alpha: 0.10),
                          width: 1.1,
                        ),
                        boxShadow: isSelected
                            ? const [
                                BoxShadow(
                                  color: Color(0x6600B7D6),
                                  blurRadius: 12,
                                ),
                              ]
                            : null,
                      ),
                      child: Text(
                        _avatars[index],
                        style: AppTextStyles.avatar,
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
            OnboardingUi.buildNextButton(
              label: 'Tiếp Theo',
              onPressed: () {
                final String inputName = _nameController.text.trim();
                Navigator.push(
                  context,
                  OnboardingUi.slide(
                    OnboardingStep2Screen(
                      name: inputName.isEmpty ? 'Chiến Binh' : inputName,
                      avatar: _avatars[_selectedIndex],
                      completeCurrentAccount: widget.completeCurrentAccount,
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
