import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/services/auth_service.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppTheme.spacing16),
        children: [
          Card(
            child: ListTile(
              leading: const Icon(Icons.cloud_sync),
              title: const Text('Cloud Sync'),
              subtitle: const Text('Backup, restore, and sync your data'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push('/settings/cloud-sync'),
            ),
          ),
          const SizedBox(height: AppTheme.spacing8),
          Card(
            child: ListTile(
              leading: const Icon(Icons.person_outline),
              title: const Text('Account'),
              subtitle:
                  Text('Logged in as ${AuthService().currentUser?.email}'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                // Account settings will be implemented here
              },
            ),
          ),
          const SizedBox(height: AppTheme.spacing8),
          Card(
            child: ListTile(
              leading: const Icon(Icons.store_outlined),
              title: const Text('Store Settings'),
              subtitle: const Text('Update your store information'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push('/store-setup'),
            ),
          ),
          const SizedBox(height: AppTheme.spacing24),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacing16),
            child: AppButton(
              label: 'Sign Out',
              onPressed: () async {
                await AuthService().signOut();
                if (context.mounted) {
                  context.go('/login');
                }
              },
              backgroundColor: Colors.red,
            ),
          ),
        ],
      ),
    );
  }
}
