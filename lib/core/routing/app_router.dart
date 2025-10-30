import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:medbill/features/auth/providers/auth_providers.dart';
import 'package:medbill/features/auth/screens/login_screen.dart';
import 'package:medbill/features/auth/screens/signup_screen.dart';
import 'package:medbill/features/bills/screens/bills_screen.dart';
import 'package:medbill/features/bills/screens/add_bill_screen.dart';
import 'package:medbill/features/bills/screens/bill_details_screen.dart';
import 'package:medbill/features/inventory/screens/medicines_screen.dart';
import 'package:medbill/features/inventory/screens/add_edit_medicine_screen.dart';
import 'package:medbill/features/analytics/presentation/pages/analytics_dashboard.dart';
import 'package:medbill/features/settings/screens/settings_screen.dart';
import 'package:medbill/features/store/screens/store_setup_screen.dart';
import 'package:medbill/features/cloud_sync/screens/cloud_sync_screen.dart';
import 'package:medbill/features/auth/domain/auth_service.dart';

final routerProvider = Provider<GoRouter>((ref) {
  // Temporarily disable auth redirect for web compatibility
  // ref.watch(authNotifierProvider);
  // final authService = ref.watch(authServiceProvider);

  return GoRouter(
    initialLocation: '/',
    // Disable auth redirect temporarily to fix web loading
    // redirect: (context, state) async {
    //   final isLoggedIn = await authService.authStateChanges.first != null;
    //   final isAuthRoute =
    //       state.matchedLocation == '/login' || state.matchedLocation == '/signup';
    //
    //   if (!isLoggedIn && !isAuthRoute) {
    //     return '/login';
    //   }
    //
    //   if (isLoggedIn && isAuthRoute) {
    //     return '/';
    //   }
    //
    //   return null;
    // },
    routes: [
      // Auth Routes
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/signup',
        builder: (context, state) => const SignupScreen(),
      ),

      // Store Setup
      GoRoute(
        path: '/store-setup',
        builder: (context, state) => const StoreSetupScreen(),
      ),

      // Main App Shell
      ShellRoute(
        builder: (context, state, child) => AppShell(child: child),
        routes: [
          // Bills Routes
          GoRoute(
            path: '/',
            builder: (context, state) => const BillsScreen(),
            routes: [
              GoRoute(
                path: 'add-bill',
                builder: (context, state) => const AddBillScreen(),
              ),
              GoRoute(
                path: 'bill/:id',
                builder: (context, state) => BillDetailsScreen(
                  billId: int.parse(state.pathParameters['id']!),
                ),
              ),
            ],
          ),

          // Inventory Routes
          GoRoute(
              path: '/inventory',
              builder: (context, state) => const MedicinesScreen(),
              routes: [
                GoRoute(
                  path: 'add-item',
                  builder: (context, state) => const AddEditMedicineScreen(),
                ),
              ]),

          // Analytics Route
          GoRoute(
            path: '/analytics',
            builder: (context, state) => const AnalyticsDashboard(),
          ),

          // Settings Routes
          GoRoute(
            path: '/settings',
            builder: (context, state) => const SettingsScreen(),
            routes: [
              GoRoute(
                path: 'cloud-sync',
                builder: (context, state) => const CloudSyncScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
    errorBuilder: (context, state) => ErrorScreen(error: state.error),
  );
});

class AppShell extends ConsumerWidget {
  final Widget child;

  const AppShell({super.key, required this.child});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: Row(
        children: [
          NavigationRail(
            extended: MediaQuery.of(context).size.width >= 800,
            destinations: const [
              NavigationRailDestination(
                icon: Icon(Icons.receipt),
                label: Text('Bills'),
              ),
              NavigationRailDestination(
                icon: Icon(Icons.inventory),
                label: Text('Inventory'),
              ),
              NavigationRailDestination(
                icon: Icon(Icons.analytics),
                label: Text('Analytics'),
              ),
              NavigationRailDestination(
                icon: Icon(Icons.settings),
                label: Text('Settings'),
              ),
            ],
            selectedIndex: _getSelectedIndex(GoRouter.of(context).routeInformationProvider.value.uri.toString()),
            onDestinationSelected: (index) {
              switch (index) {
                case 0:
                  context.go('/');
                  break;
                case 1:
                  context.go('/inventory');
                  break;
                case 2:
                  context.go('/analytics');
                  break;
                case 3:
                  context.go('/settings');
                  break;
              }
            },
          ),
          Expanded(child: child),
        ],
      ),
    );
  }

  int _getSelectedIndex(String location) {
    if (location.startsWith('/inventory')) return 1;
    if (location.startsWith('/analytics')) return 2;
    if (location.startsWith('/settings')) return 3;
    return 0;
  }
}

class ErrorScreen extends StatelessWidget {
  final Exception? error;

  const ErrorScreen({super.key, this.error});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.red,
            ),
            const SizedBox(height: 16),
            Text(
              'Something went wrong',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            if (error != null)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  error.toString(),
                  textAlign: TextAlign.center,
                ),
              ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => context.go('/'),
              child: const Text('Go Home'),
            ),
          ],
        ),
      ),
    );
  }
}