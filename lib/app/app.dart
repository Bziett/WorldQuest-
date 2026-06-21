import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:wordquest/core/constants/app_constants.dart';
import 'package:wordquest/core/routing/app_router.dart';
import 'package:wordquest/core/theme/app_theme.dart';
import 'package:wordquest/core/theme/theme_mode_controller.dart';

class WordQuestApp extends ConsumerStatefulWidget {
  const WordQuestApp({super.key});

  @override
  ConsumerState<WordQuestApp> createState() => _WordQuestAppState();
}

class _WordQuestAppState extends ConsumerState<WordQuestApp> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      return ref.read(themeModeControllerProvider.notifier).loadThemeMode();
    });
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(goRouterProvider);
    final themeMode = ref.watch(themeModeControllerProvider);

    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: AppConstants.appName,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: themeMode,
      routerConfig: router,
    );
  }
}
