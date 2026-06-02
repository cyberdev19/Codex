import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/services/backend_bootstrap.dart';
import '../../auth/controllers/auth_controller.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authAction = ref.watch(authControllerProvider);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Settings', style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 16),
        Card(
          child: SwitchListTile(
            value: true,
            onChanged: (_) {},
            secondary: const Icon(Icons.notifications_active_outlined),
            title: const Text('Order notifications'),
            subtitle: const Text('Escrow, delivery, and seller chat updates'),
          ),
        ),
        const Card(
          child: ListTile(
            leading: Icon(Icons.language),
            title: Text('Language'),
            subtitle: Text('English'),
          ),
        ),
        Card(
          child: ListTile(
            leading: const Icon(Icons.cloud_done_outlined),
            title: const Text('Firebase backend'),
            subtitle: Text(
              BackendBootstrap.firebaseReady ? 'Connected' : 'Not configured',
            ),
          ),
        ),
        Card(
          child: ListTile(
            leading: const Icon(Icons.storage_outlined),
            title: const Text('Supabase services'),
            subtitle: Text(
              BackendBootstrap.supabaseReady ? 'Connected' : 'Not configured',
            ),
          ),
        ),
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: authAction.isLoading
              ? null
              : () {
                  ref.read(authControllerProvider.notifier).signOut();
                },
          icon: authAction.isLoading
              ? const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.logout),
          label: const Text('Sign out'),
        ),
      ],
    );
  }
}
