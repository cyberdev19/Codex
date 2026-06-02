import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/app_error_banner.dart';
import '../controllers/profile_controller.dart';
import '../models/profile_model.dart';

class ProfilePage extends ConsumerStatefulWidget {
  const ProfilePage({super.key});

  @override
  ConsumerState<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends ConsumerState<ProfilePage> {
  final _nameController = TextEditingController();
  final _locationController = TextEditingController();
  final _phoneController = TextEditingController();

  bool _hasHydrated = false;

  @override
  void dispose() {
    _nameController.dispose();
    _locationController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final profileState = ref.watch(profileControllerProvider);

    ref.listen(profileControllerProvider, (previous, next) {
      next.whenOrNull(
        data: _hydrateFields,
      );
    });

    return profileState.when(
      loading: _buildLoading,
      error: (error, _) => _buildError(
        context,
        error.toString(),
      ),
      data: (profile) {
        _hydrateFields(profile);

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text('Profile', style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 16),
            Row(
              children: [
                const CircleAvatar(
                  radius: 34,
                  child: Icon(Icons.person, size: 36),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        profile.displayName,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      Text(
                        profile.location.isEmpty ? 'Ghana' : profile.location,
                      ),
                    ],
                  ),
                ),
                IconButton.filledTonal(
                  onPressed: () {},
                  icon: const Icon(Icons.qr_code_2),
                ),
              ],
            ),
            const SizedBox(height: 18),
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Full name'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _locationController,
              decoration: const InputDecoration(labelText: 'Delivery area'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _phoneController,
              decoration: const InputDecoration(
                labelText: 'Mobile money number',
              ),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: profileState.isLoading ? null : _saveProfile,
              icon: profileState.isLoading
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.save),
              label: const Text('Save profile'),
            ),
            const SizedBox(height: 18),
            const _ProfileStatRow(label: 'Escrow orders', value: '12'),
            const _ProfileStatRow(label: 'Following sellers', value: '48'),
            const _ProfileStatRow(label: 'Saved products', value: '26'),
          ],
        );
      },
    );
  }

  Widget _buildLoading() {
    return const Center(child: CircularProgressIndicator());
  }

  Widget _buildError(BuildContext context, String message) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Profile', style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 16),
        AppErrorBanner(message: message),
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: () {
            ref.read(profileControllerProvider.notifier).refreshProfile();
          },
          icon: const Icon(Icons.refresh),
          label: const Text('Retry'),
        ),
      ],
    );
  }

  void _hydrateFields(ShopperProfile profile) {
    if (_hasHydrated) {
      return;
    }

    _nameController.text = profile.displayName;
    _locationController.text = profile.location;
    _phoneController.text = profile.phoneNumber;
    _hasHydrated = true;
  }

  Future<void> _saveProfile() async {
    final saved =
        await ref.read(profileControllerProvider.notifier).saveProfile(
              displayName: _nameController.text,
              location: _locationController.text,
              phoneNumber: _phoneController.text,
            );

    if (!mounted) {
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(saved ? 'Profile saved.' : 'Profile could not be saved.'),
      ),
    );
  }
}

class _ProfileStatRow extends StatelessWidget {
  const _ProfileStatRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        title: Text(label),
        trailing: Text(value, style: Theme.of(context).textTheme.titleMedium),
      ),
    );
  }
}
