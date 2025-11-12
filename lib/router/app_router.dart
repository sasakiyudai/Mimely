import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/supabase_provider.dart';
import '../screens/auth/sign_in_screen.dart';
import '../screens/auth/sign_up_screen.dart';
import '../screens/main/main_screen.dart';
import '../screens/detail/meme_detail_screen.dart';
import '../screens/chat/chat_detail_screen.dart';
import '../screens/splash_screen.dart';

// Router provider
final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);

  return GoRouter(
    initialLocation: '/',
    redirect: (context, state) {
      // Handle auth state
      return authState.when(
        data: (auth) {
          final isAuthenticated = auth.session != null;
          final isAuthRoute = state.matchedLocation.startsWith('/auth');

          // If not authenticated and not on auth route, redirect to sign in
          if (!isAuthenticated && !isAuthRoute) {
            return '/auth/signin';
          }

          // If authenticated and on auth route, redirect to home
          if (isAuthenticated && isAuthRoute) {
            return '/';
          }

          return null;
        },
        loading: () => null,
        error: (_, __) => '/auth/signin',
      );
    },
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/auth/signin',
        builder: (context, state) => const SignInScreen(),
      ),
      GoRoute(
        path: '/auth/signup',
        builder: (context, state) => const SignUpScreen(),
      ),
      GoRoute(
        path: '/main',
        builder: (context, state) => const MainScreen(),
        routes: [
          GoRoute(
            path: 'detail/:id',
            builder: (context, state) {
              final id = state.pathParameters['id']!;
              return MemeDetailScreen(memeId: id);
            },
          ),
          GoRoute(
            path: 'chat/:id',
            builder: (context, state) {
              final id = state.pathParameters['id']!;
              return ChatDetailScreen(chatId: id);
            },
          ),
        ],
      ),
    ],
  );
});

// Navigation extensions
extension RouterExtensions on BuildContext {
  void goToSignIn() => go('/auth/signin');
  void goToSignUp() => go('/auth/signup');
  void goToMain() => go('/main');
}
