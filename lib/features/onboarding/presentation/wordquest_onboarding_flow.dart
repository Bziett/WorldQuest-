import 'package:flutter/material.dart';

import 'step1_name_avatar_screen.dart';

class WordQuestOnboardingFlow extends StatelessWidget {
  const WordQuestOnboardingFlow({
    super.key,
    this.completeCurrentAccount = false,
    this.initialName,
    this.initialAvatar,
  });

  final bool completeCurrentAccount;
  final String? initialName;
  final String? initialAvatar;

  @override
  Widget build(BuildContext context) {
    return OnboardingStep1Screen(
      completeCurrentAccount: completeCurrentAccount,
      initialName: initialName,
      initialAvatar: initialAvatar,
    );
  }
}
