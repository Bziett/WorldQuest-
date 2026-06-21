import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:wordquest/core/services/supabase_service.dart';
import 'package:wordquest/features/auth/data/services/auth_service.dart';
import 'package:wordquest/features/auth/presentation/welcome_screen.dart';
import 'package:wordquest/features/auth/presentation/sign_in_screen.dart';
import 'package:wordquest/features/auth/presentation/create_account_screen.dart';
import 'package:wordquest/features/auth/presentation/forgot_password_screen.dart';
import 'package:wordquest/features/onboarding/presentation/wordquest_onboarding_flow.dart';
import 'package:wordquest/features/home/presentation/wordquest_home_screen.dart';
import 'package:wordquest/features/auth/presentation/password_update_screen.dart';

final authStateProvider = StreamProvider<AuthState>((ref) {
  final SupabaseClient? client = SupabaseService.client;
  if (client == null) {
    return const Stream<AuthState>.empty();
  }
  return client.auth.onAuthStateChange;
});

final goRouterProvider = Provider<GoRouter>((ref) {
  final authStateAsync = ref.watch(authStateProvider);

  return GoRouter(
    initialLocation: '/',
    redirect: (context, state) {
      final authState = authStateAsync.value;
      final session = authState?.session;
      final event = authState?.event;

      final isGoingToAuthOptions = state.matchedLocation == '/' || 
                                   state.matchedLocation == '/welcome' ||
                                   state.matchedLocation == '/sign-in' ||
                                   state.matchedLocation == '/sign-up' ||
                                   state.matchedLocation == '/forgot-password';

      // Password recovery redirect
      if (event == AuthChangeEvent.passwordRecovery) {
        return '/update-password';
      }

      if (session == null) {
        if (!isGoingToAuthOptions) return '/welcome';
        return null; // Stay on auth screens
      }

      // User is logged in
      final user = session.user;
      final onboardingCompleted = AuthService.isOnboardingCompleted(user);

      if (!onboardingCompleted) {
        if (state.matchedLocation != '/onboarding') {
          return '/onboarding';
        }
        return null;
      }

      // Logged in & Onboarding completed
      if (isGoingToAuthOptions || state.matchedLocation == '/onboarding') {
        return '/home';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/',
        redirect: (context, state) => '/welcome',
      ),
      GoRoute(
        path: '/welcome',
        builder: (context, state) => const WelcomeScreen(),
      ),
      GoRoute(
        path: '/sign-in',
        builder: (context, state) => const SignInScreen(),
      ),
      GoRoute(
        path: '/sign-up',
        builder: (context, state) => const CreateAccountScreen(),
      ),
      GoRoute(
        path: '/forgot-password',
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: '/update-password',
        builder: (context, state) => PasswordUpdateScreen.recovery(
          onCompleted: () => context.go('/home'),
        ),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => WordQuestOnboardingFlow(
          completeCurrentAccount: true,
          initialName: AuthService.displayNameOf(SupabaseService.client?.auth.currentUser),
          initialAvatar: AuthService.avatarEmojiOf(SupabaseService.client?.auth.currentUser),
        ),
      ),
      GoRoute(
        path: '/home',
        builder: (context, state) => WordQuestHomeScreen(
          displayName: AuthService.displayNameOf(SupabaseService.client?.auth.currentUser),
        ),
      ),
    ],
  );
});
