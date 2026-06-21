import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:wordquest/core/constants/supabase_constants.dart';
import 'package:wordquest/core/services/supabase_service.dart';
import 'package:wordquest/core/utils/app_logger.dart';

class AuthService {
  const AuthService._();
  static const String _passwordReadyKey = 'password_ready';
  static const String _onboardingCompletedKey = 'onboarding_completed';
  static const String _avatarEmojiKey = 'avatar_emoji';
  static const String _warriorClassKey = 'warrior_class';

  static SupabaseClient get _client {
    final SupabaseClient? client = SupabaseService.client;
    if (client == null) {
      throw StateError(
        'Supabase is not configured. Provide SUPABASE_URL and SUPABASE_ANON_KEY.',
      );
    }
    return client;
  }

  static User? get currentUser => SupabaseService.client?.auth.currentUser;

  static Future<AuthResponse> signUpWithEmail({
    required String email,
    required String password,
    String? displayName,
    Map<String, dynamic>? additionalMetadata,
  }) {
    final Map<String, dynamic> metadata = <String, dynamic>{
      ...?additionalMetadata,
    };
    if (displayName != null && displayName.trim().isNotEmpty) {
      metadata['display_name'] = displayName.trim();
    }

    return _client.auth.signUp(
      email: email,
      password: password,
      data: metadata.isEmpty ? null : metadata,
      emailRedirectTo: _authRedirectTo,
    );
  }

  static Future<AuthResponse> signInWithEmail({
    required String email,
    required String password,
  }) {
    return _client.auth.signInWithPassword(email: email, password: password);
  }

  static Future<AuthResponse> signInAnonymously() {
    return _client.auth.signInAnonymously();
  }

  static Future<bool> signInWithGoogle() {
    return _client.auth.signInWithOAuth(
      OAuthProvider.google,
      redirectTo: _authRedirectTo,
    );
  }

  static Future<void> signOut() {
    return _client.auth.signOut();
  }

  static Future<void> sendPasswordResetEmail({required String email}) {
    return _client.auth.resetPasswordForEmail(
      email,
      redirectTo: _authRedirectTo,
    );
  }

  static Future<UserResponse> setPasswordForCurrentUser({
    required String newPassword,
  }) {
    return updatePasswordForCurrentUser(
      newPassword: newPassword,
      markPasswordReady: true,
    );
  }

  static Future<UserResponse> resetPasswordForCurrentUser({
    required String newPassword,
  }) {
    return updatePasswordForCurrentUser(newPassword: newPassword);
  }

  static Future<UserResponse> updatePasswordForCurrentUser({
    required String newPassword,
    bool markPasswordReady = false,
  }) {
    Map<String, dynamic>? metadata;
    if (markPasswordReady) {
      metadata = Map<String, dynamic>.from(
        currentUser?.userMetadata ?? <String, dynamic>{},
      );
      metadata[_passwordReadyKey] = true;
    }

    return _client.auth.updateUser(
      UserAttributes(password: newPassword, data: metadata),
    );
  }

  static Future<void> completeCurrentUserOnboarding({
    required String displayName,
    required String avatarEmoji,
    required String warriorClass,
  }) async {
    final User? user = currentUser;
    if (user == null) {
      throw StateError('No signed-in user to complete onboarding.');
    }

    final Map<String, dynamic> metadata = Map<String, dynamic>.from(
      user.userMetadata ?? <String, dynamic>{},
    );
    metadata['display_name'] = displayName.trim();
    metadata[_avatarEmojiKey] = avatarEmoji.trim();
    metadata[_warriorClassKey] = warriorClass.trim();
    metadata[_onboardingCompletedKey] = true;

    await _client.auth.updateUser(UserAttributes(data: metadata));
    await syncCurrentUserProfile(displayName: displayName.trim());
  }

  static Future<void> syncCurrentUserProfile({
    String? displayName,
    String? avatarUrl,
  }) async {
    final User? user = currentUser;
    if (user == null) {
      return;
    }

    try {
      await _client.from('profiles').upsert(<String, dynamic>{
        'id': user.id,
        'display_name': displayName ?? displayNameOf(user),
        'avatar_url': avatarUrl ?? avatarUrlOf(user),
      }, onConflict: 'id');
    } on PostgrestException catch (error) {
      AppLogger.log('Profile sync failed: ${error.message}');
    } on Object catch (error) {
      AppLogger.log('Profile sync failed: $error');
    }
  }

  static Future<void> updateCurrentUserDisplayName(String displayName) async {
    final String trimmedName = displayName.trim();
    if (trimmedName.isEmpty) {
      throw ArgumentError('Display name cannot be empty.');
    }

    final User? user = currentUser;
    if (user == null) {
      throw StateError('No signed-in user.');
    }

    final Map<String, dynamic> metadata = Map<String, dynamic>.from(
      user.userMetadata ?? <String, dynamic>{},
    );
    metadata['display_name'] = trimmedName;

    await _client.auth.updateUser(UserAttributes(data: metadata));
    await syncCurrentUserProfile(displayName: trimmedName);
  }

  static Set<String> providersOf(User? user) {
    if (user == null) {
      return <String>{};
    }

    final Set<String> providers = <String>{};

    final dynamic providerList = user.appMetadata['providers'];
    if (providerList is List) {
      for (final dynamic provider in providerList) {
        if (provider is String && provider.trim().isNotEmpty) {
          providers.add(provider.trim());
        }
      }
    }

    final dynamic primaryProvider = user.appMetadata['provider'];
    if (primaryProvider is String && primaryProvider.trim().isNotEmpty) {
      providers.add(primaryProvider.trim());
    }

    return providers;
  }

  static bool hasEmailProvider(User? user) {
    return providersOf(user).contains('email');
  }

  static bool hasGoogleProvider(User? user) {
    return providersOf(user).contains('google');
  }

  static bool hasPasswordCredential(User? user) {
    if (hasEmailProvider(user)) {
      return true;
    }

    final dynamic passwordReady = user?.userMetadata?[_passwordReadyKey];
    if (passwordReady is bool) {
      return passwordReady;
    }
    if (passwordReady is String) {
      return passwordReady.toLowerCase() == 'true';
    }
    return false;
  }

  static bool isOnboardingCompleted(User? user) {
    if (user == null) {
      return false;
    }

    final dynamic onboardingCompleted =
        user.userMetadata?[_onboardingCompletedKey];
    if (onboardingCompleted is bool) {
      return onboardingCompleted;
    }
    if (onboardingCompleted is String) {
      return onboardingCompleted.toLowerCase() == 'true';
    }

    if (hasGoogleProvider(user)) {
      final String? warriorClass = warriorClassOf(user);
      return warriorClass != null;
    }

    return true;
  }

  static bool canSetPassword(User? user) {
    final String? email = user?.email;
    final bool hasEmail = email != null && email.trim().isNotEmpty;
    return hasEmail && hasGoogleProvider(user) && !hasPasswordCredential(user);
  }

  static String? get _authRedirectTo {
    final String redirectTo = SupabaseConstants.authRedirectTo.trim();
    if (redirectTo.isEmpty) {
      return null;
    }
    return redirectTo;
  }

  static String displayNameOf(User? user) {
    if (user == null) {
      return 'Player';
    }

    final Map<String, dynamic> metadata = Map<String, dynamic>.from(
      user.userMetadata ?? <String, dynamic>{},
    );

    const List<String> nameKeys = <String>[
      'display_name',
      'full_name',
      'name',
      'given_name',
      'nickname',
    ];
    for (final String key in nameKeys) {
      final dynamic name = metadata[key];
      if (name is String && name.trim().isNotEmpty) {
        return name.trim();
      }
    }

    final String? email = user.email;
    if (email != null && email.contains('@')) {
      return email.split('@').first;
    }

    return 'Player';
  }

  static String? avatarEmojiOf(User? user) {
    final dynamic value = user?.userMetadata?[_avatarEmojiKey];
    if (value is String && value.trim().isNotEmpty) {
      return value.trim();
    }
    return null;
  }

  static String? warriorClassOf(User? user) {
    final dynamic value = user?.userMetadata?[_warriorClassKey];
    if (value is String && value.trim().isNotEmpty) {
      return value.trim();
    }
    return null;
  }

  static String? avatarUrlOf(User? user) {
    final Map<String, dynamic> metadata = Map<String, dynamic>.from(
      user?.userMetadata ?? <String, dynamic>{},
    );

    const List<String> avatarKeys = <String>['avatar_url', 'picture'];
    for (final String key in avatarKeys) {
      final dynamic value = metadata[key];
      if (value is String && value.trim().isNotEmpty) {
        return value.trim();
      }
    }

    return null;
  }
}
