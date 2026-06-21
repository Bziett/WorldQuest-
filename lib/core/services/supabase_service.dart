import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:wordquest/core/constants/supabase_constants.dart';

class SupabaseService {
  const SupabaseService._();

  static Future<void> initialize() async {
    if (!SupabaseConstants.isConfigured) {
      return;
    }

    await Supabase.initialize(
      url: SupabaseConstants.url,
      anonKey: SupabaseConstants.anonKey,
    );
  }

  static SupabaseClient? get client {
    if (!SupabaseConstants.isConfigured) {
      return null;
    }
    return Supabase.instance.client;
  }
}
