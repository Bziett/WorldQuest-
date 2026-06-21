import 'package:flutter_dotenv/flutter_dotenv.dart';

class SupabaseConstants {
  const SupabaseConstants._();

  static String get url => dotenv.env['SUPABASE_URL'] ?? '';
  static String get anonKey => dotenv.env['SUPABASE_ANON_KEY'] ?? '';
  static String get authRedirectTo => dotenv.env['SUPABASE_AUTH_REDIRECT_TO'] ?? 'wordquest://auth-callback';

  static bool get isConfigured => url.isNotEmpty && anonKey.isNotEmpty;
}
