import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/screens/splash_screen.dart';
import '../../features/auth/screens/login_screen.dart';
import '../../features/auth/screens/signup_screen.dart';
import '../../features/auth/screens/forgot_password_screen.dart';
import '../../features/auth/screens/onboarding_screen.dart';
import '../../features/client/home/main_screen.dart';
import '../../features/client/bookings/waiting_room_screen.dart';
import '../../features/client/home/screens/session_detail_screen.dart';
import '../../features/client/home/screens/wellness_detail_screen.dart';
import '../../features/client/settings/settings_screen.dart';

class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: '/',
    debugLogDiagnostics: true,
    routes: [
      // Splash Screen
      GoRoute(
        path: '/',
        name: 'splash',
        builder: (context, state) => const SplashScreen(),
      ),

      // Auth Routes
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/signup',
        name: 'signup',
        builder: (context, state) => const SignupScreen(),
      ),
      GoRoute(
        path: '/forgot-password',
        name: 'forgot-password',
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: '/onboarding',
        name: 'onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),

      // Main App Routes (with bottom navigation)
      GoRoute(
        path: '/home',
        name: 'home',
        builder: (context, state) => const MainScreen(initialIndex: 0),
      ),
      GoRoute(
        path: '/therapists',
        name: 'therapists',
        builder: (context, state) => const MainScreen(initialIndex: 1),
      ),
      GoRoute(
        path: '/messages',
        name: 'messages',
        builder: (context, state) => const MainScreen(initialIndex: 2),
      ),
      GoRoute(
        path: '/profile',
        name: 'profile',
        builder: (context, state) => const MainScreen(initialIndex: 3),
      ),

      // Nested Routes
      GoRoute(
        path: '/waiting-room/:appointmentId',
        name: 'waiting-room',
        builder: (context, state) {
          final appointmentId = state.pathParameters['appointmentId']!;
          return WaitingRoomScreen(appointmentId: appointmentId);
        },
      ),

      // Session Detail
      GoRoute(
        path: '/session/:sessionId',
        name: 'session-detail',
        builder: (context, state) {
          final sessionId = state.pathParameters['sessionId']!;
          return SessionDetailScreen(sessionId: sessionId);
        },
      ),

      // Wellness Detail
      GoRoute(
        path: '/wellness/:contentId',
        name: 'wellness-detail',
        builder: (context, state) {
          final contentId = state.pathParameters['contentId']!;
          return WellnessDetailScreen(contentId: contentId);
        },
      ),

      // Settings
      GoRoute(
        path: '/settings',
        name: 'settings',
        builder: (context, state) => const SettingsScreen(),
      ),
    ],

    // Error handling
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text('Page not found: ${state.uri}'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => context.go('/'),
              child: const Text('Go Home'),
            ),
          ],
        ),
      ),
    ),
  );
}
