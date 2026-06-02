import 'package:flutter/material.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final nameController = TextEditingController(text: 'Ama Mensah');
  final locationController = TextEditingController(text: 'Osu, Accra');
  final phoneController = TextEditingController(text: '+233 24 000 0000');

  @override
  void dispose() {
    nameController.dispose();
    locationController.dispose();
    phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Profile', style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 16),
        Row(
          children: [
            const CircleAvatar(radius: 34, child: Icon(Icons.person, size: 36)),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    nameController.text,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  Text(locationController.text),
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
          controller: nameController,
          decoration: const InputDecoration(labelText: 'Full name'),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: locationController,
          decoration: const InputDecoration(labelText: 'Delivery area'),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: phoneController,
          decoration: const InputDecoration(labelText: 'Mobile money number'),
        ),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: () => setState(() {}),
          icon: const Icon(Icons.save),
          label: const Text('Save profile'),
        ),
        const SizedBox(height: 18),
        const _ProfileStatRow(label: 'Escrow orders', value: '12'),
        const _ProfileStatRow(label: 'Following sellers', value: '48'),
        const _ProfileStatRow(label: 'Saved products', value: '26'),
      ],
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
