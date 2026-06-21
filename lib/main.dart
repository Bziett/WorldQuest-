import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'app/app.dart';
import 'core/services/notification_service.dart';
import 'core/services/supabase_service.dart';
import 'core/utils/app_logger.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await dotenv.load(fileName: ".env");
  } catch (e) {
    AppLogger.log('Could not load .env file: $e');
  }

  try {
    await SupabaseService.initialize();
  } catch (error) {
    AppLogger.log('Supabase init skipped: $error');
  }

  try {
    await NotificationService.initialize();
  } catch (error) {
    AppLogger.log('Notification init skipped: $error');
  }

  runApp(const ProviderScope(child: WordQuestApp()));
}
