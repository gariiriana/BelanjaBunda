import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:belanjabunda/core/theme/colors.dart';
import 'package:belanjabunda/features/auth/presentation/providers/auth_provider.dart';

// Import Screens
import 'package:belanjabunda/features/auth/presentation/screens/login_screen.dart';
import 'package:belanjabunda/features/auth/presentation/screens/register_screen.dart';
import 'package:belanjabunda/features/auth/presentation/screens/forgot_password_screen.dart';
import 'package:belanjabunda/features/auth/presentation/screens/onboarding_screen.dart';
import 'package:belanjabunda/features/customer/presentation/screens/customer_home_screen.dart';
import 'package:belanjabunda/features/customer/presentation/screens/category_products_screen.dart';
import 'package:belanjabunda/features/customer/presentation/screens/notifications_screen.dart';
import 'package:belanjabunda/features/customer/presentation/screens/promo_voucher_screen.dart';
import 'package:belanjabunda/features/customer/presentation/screens/pilih_lokasi_screen.dart';
import 'package:belanjabunda/features/customer/presentation/screens/gabung_member_screen.dart';
import 'package:belanjabunda/features/courier/presentation/screens/courier_dashboard_screen.dart';
import 'package:belanjabunda/features/admin/presentation/screens/admin_dashboard_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authProvider);

  return GoRouter(
    initialLocation: '/',
    redirect: (context, state) {
      final isLoggingIn = state.matchedLocation == '/login' ||
          state.matchedLocation == '/register' ||
          state.matchedLocation == '/forgot-password' ||
          state.matchedLocation == '/onboarding';

      if (authState is AuthInitial || authState is AuthLoading) {
        return null; // Stay on current screen during loading (Splash)
      }

      if (authState is Unauthenticated) {
        return isLoggingIn ? null : '/onboarding';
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
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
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
        path: '/customer/category/:id',
        builder: (context, state) => CategoryProductsScreen(
          categoryId: state.pathParameters['id'] ?? '',
        ),
      ),
      GoRoute(
        path: '/customer/notifications',
        builder: (context, state) => const NotificationsScreen(),
      ),
      GoRoute(
        path: '/customer/promo-voucher',
        builder: (context, state) => const PromoVoucherScreen(),
      ),
      GoRoute(
        path: '/customer/pilih-lokasi',
        builder: (context, state) => const PilihLokasiScreen(),
      ),
      GoRoute(
        path: '/customer/gabung-member',
        builder: (context, state) => const GabungMemberScreen(),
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
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              'assets/images/logo.png',
              height: 160,
              fit: BoxFit.contain,
            ),
            const SizedBox(height: 24),
            const Text(
              'Belanja Mudah, Bunda Tenang',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: AppColors.primaryLight,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 48),
            const SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                color: AppColors.primary,
                strokeWidth: 2.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
