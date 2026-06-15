import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:belanjabunda/features/auth/presentation/providers/auth_provider.dart';

// Import Screens (we will create them next)
import 'package:belanjabunda/features/auth/presentation/screens/login_screen.dart';
import 'package:belanjabunda/features/auth/presentation/screens/register_screen.dart';
import 'package:belanjabunda/features/auth/presentation/screens/forgot_password_screen.dart';
import 'package:belanjabunda/features/customer/presentation/screens/customer_home_screen.dart';
import 'package:belanjabunda/features/courier/presentation/screens/courier_dashboard_screen.dart';
import 'package:belanjabunda/features/admin/presentation/screens/admin_dashboard_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authProvider);

  return GoRouter(
    initialLocation: '/',
    redirect: (context, state) {
      final isLoggingIn = state.matchedLocation == '/login' ||
          state.matchedLocation == '/register' ||
          state.matchedLocation == '/forgot-password';

      if (authState is AuthInitial || authState is AuthLoading) {
        return null; // Stay on current screen during loading (Splash)
      }

      if (authState is Unauthenticated) {
        return isLoggingIn ? null : '/login';
      }

      if (authState is Authenticated) {
        final role = authState.user.role;
        
        if (isLoggingIn || state.matchedLocation == '/') {
          if (role == 'admin') return '/admin';
          if (role == 'courier') return '/courier';
          return '/customer';
        }

        // Role-based route guarding
        if (state.matchedLocation.startsWith('/admin') && role != 'admin') {
          return '/customer';
        }
        if (state.matchedLocation.startsWith('/courier') && role != 'courier') {
          return '/customer';
        }
        if (state.matchedLocation.startsWith('/customer') && role != 'customer') {
          if (role == 'admin') return '/admin';
          if (role == 'courier') return '/courier';
        }
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/forgot-password',
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: '/customer',
        builder: (context, state) => const CustomerHomeScreen(),
      ),
      GoRoute(
        path: '/courier',
        builder: (context, state) => const CourierDashboardScreen(),
      ),
      GoRoute(
        path: '/admin',
        builder: (context, state) => const AdminDashboardScreen(),
      ),
    ],
  );
});

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.shopping_basket, size: 80, color: Color(0xff2e7d32)),
            SizedBox(height: 16),
            Text(
              'BelanjaBunda',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Color(0xff2e7d32),
              ),
            ),
            SizedBox(height: 16),
            CircularProgressIndicator(color: Color(0xff2e7d32)),
          ],
        ),
      ),
    );
  }
}
