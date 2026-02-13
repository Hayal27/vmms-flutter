import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../screens/login_screen.dart';
import '../screens/home_screen.dart';
import '../screens/material_dashboard_screen.dart';
import '../screens/materials_list_screen.dart';
import '../screens/approval_inbox_screen.dart';
import '../screens/guest_material_registration_screen.dart';
import '../screens/profile_screen.dart';
import '../screens/reports_screen.dart';
import '../services/storage_service.dart';
import '../widgets/bottom_navigation_wrapper.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: StorageService.isLoggedIn() ? '/home' : '/login',
    routes: [
      // Authentication Routes
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (context, state) => const LoginScreen(),
      ),
      
      // Main App Routes with Bottom Navigation
      ShellRoute(
        builder: (context, state, child) => BottomNavigationWrapper(child: child),
        routes: [
          GoRoute(
            path: '/home',
            name: 'home',
            builder: (context, state) => const HomeScreen(),
          ),
          GoRoute(
            path: '/materials',
            name: 'materials',
            builder: (context, state) => const MaterialsListScreen(),
            routes: [
              GoRoute(
                path: '/dashboard',
                name: 'material-dashboard',
                builder: (context, state) => const MaterialDashboardScreen(),
              ),
              GoRoute(
                path: '/register',
                name: 'guest-registration',
                builder: (context, state) => const GuestMaterialRegistrationScreen(),
              ),
            ],
          ),
          GoRoute(
            path: '/approvals',
            name: 'approvals',
            builder: (context, state) => const ApprovalInboxScreen(),
          ),
          GoRoute(
            path: '/reports',
            name: 'reports',
            builder: (context, state) => const ReportsScreen(),
          ),
          GoRoute(
            path: '/profile',
            name: 'profile',
            builder: (context, state) => const ProfileScreen(),
          ),
        ],
      ),
    ],
    redirect: (context, state) {
      final isLoggedIn = StorageService.isLoggedIn();
      final isLoginRoute = state.matchedLocation == '/login';
      
      // If not logged in and not on login page, redirect to login
      if (!isLoggedIn && !isLoginRoute) {
        return '/login';
      }
      
      // If logged in and on login page, redirect to home
      if (isLoggedIn && isLoginRoute) {
        return '/home';
      }
      
      return null; // No redirect needed
    },
  );
});

// Navigation Helper
class AppNavigation {
  static void goToLogin(BuildContext context) {
    context.go('/login');
  }
  
  static void goToHome(BuildContext context) {
    context.go('/home');
  }
  
  static void goToMaterials(BuildContext context) {
    context.go('/materials');
  }
  
  static void goToMaterialDashboard(BuildContext context) {
    context.go('/materials/dashboard');
  }
  
  static void goToGuestRegistration(BuildContext context) {
    context.go('/materials/register');
  }
  
  static void goToApprovals(BuildContext context) {
    context.go('/approvals');
  }
  
  static void goToReports(BuildContext context) {
    context.go('/reports');
  }
  
  static void goToProfile(BuildContext context) {
    context.go('/profile');
  }
  
  static void logout(BuildContext context) async {
    await StorageService.clearAllData();
    if (context.mounted) {
      context.go('/login');
    }
  }
}
