import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'route_names.dart';
import '../shared/widgets/app_shell.dart';
import '../features/onboarding/ui/pages/onboarding_page.dart';
import '../features/passwords/ui/pages/add_password_page.dart';
import '../features/passwords/ui/pages/password_detail_page.dart';
import '../features/passwords/cubit/passwords_list_cubit.dart';
import '../features/audit/ui/pages/weak_passwords_page.dart';
import '../features/audit/ui/pages/reused_passwords_page.dart';
import '../features/audit/ui/pages/old_passwords_page.dart';
import '../features/audit/cubit/password_audit_cubit.dart';
import '../core/di/service_locator.dart';

class AppRouter {
  static final router = GoRouter(
    initialLocation: RouteNames.home,
    routes: [
      // Main app with bottom navigation
      GoRoute(
        path: RouteNames.home,
        name: RouteNames.home,
        builder: (context, state) => const AppShell(),
      ),
      // Onboarding (shown for first-time users)
      GoRoute(
        path: RouteNames.onboarding,
        name: RouteNames.onboarding,
        builder: (context, state) => const OnboardingPage(),
      ),
      // Add Password
      GoRoute(
        path: RouteNames.addPassword,
        name: 'add-password',
        builder: (context, state) {
          final args = state.extra as Map<String, dynamic>?;
          return BlocProvider(
            create: (context) => sl<PasswordsListCubit>(),
            child: AddPasswordPage(key: UniqueKey(), args: args),
          );
        },
      ),
      // Password Detail
      GoRoute(
        path: RouteNames.passwordDetail,
        name: 'password-detail',
        builder: (context, state) {
          final password = state.extra as dynamic;
          if (password == null) {
            return Scaffold(
              backgroundColor: const Color(0xFF0F172A),
              body: Center(
                child: Text(
                  'Password not found',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            );
          }
          return BlocProvider(
            create: (context) => sl<PasswordsListCubit>(),
            child: PasswordDetailPage(password: password),
          );
        },
      ),
      // Weak Passwords Detail
      GoRoute(
        path: '/audit/weak',
        name: 'weak-passwords',
        builder: (context, state) {
          final issues = state.extra as List<AuditIssue>? ?? [];
          return WeakPasswordsPage(issues: issues);
        },
      ),
      // Reused Passwords Detail
      GoRoute(
        path: '/audit/reused',
        name: 'reused-passwords',
        builder: (context, state) {
          final issues = state.extra as List<AuditIssue>? ?? [];
          return ReusedPasswordsPage(issues: issues);
        },
      ),
      // Old Passwords Detail
      GoRoute(
        path: '/audit/old',
        name: 'old-passwords',
        builder: (context, state) {
          final issues = state.extra as List<AuditIssue>? ?? [];
          return OldPasswordsPage(issues: issues);
        },
      ),
    ],

    // Error handling
    errorBuilder: (context, state) => Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      body: Center(
        child: Text(
          'Page not found: ${state.uri}',
          style: const TextStyle(color: Colors.white),
        ),
      ),
    ),
  );
}

