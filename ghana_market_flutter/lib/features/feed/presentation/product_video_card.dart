import 'package:flutter/material.dart';

import '../../../core/models/product.dart';
import '../../checkout/presentation/checkout_sheet.dart';

class ProductVideoCard extends StatelessWidget {
  const ProductVideoCard({
    super.key,
    required this.product,
    required this.following,
  });

  final Product product;
  final bool following;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Stack(
          fit: StackFit.expand,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: product.colors,
                ),
              ),
              child: Center(
                child: Icon(
                  _categoryIcon(product.category),
                  color: Colors.white.withValues(alpha: .88),
                  size: 118,
                ),
              ),
            ),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: .10),
                    Colors.black.withValues(alpha: .70),
                  ],
                ),
              ),
            ),
            Positioned(
              top: 18,
              left: 18,
              child: Chip(
                avatar: Icon(
                  following ? Icons.verified : Icons.local_fire_department,
                  size: 18,
                ),
                label:
                    Text(following ? 'Following seller' : 'Trending in Ghana'),
              ),
            ),
            Positioned(
              right: 12,
              bottom: 116,
              child: Column(
                children: [
                  _ActionButton(icon: Icons.favorite, label: product.likes),
                  const _ActionButton(icon: Icons.comment, label: 'Chat'),
                  const _ActionButton(icon: Icons.bookmark, label: 'Save'),
                  const _ActionButton(icon: Icons.share, label: 'Share'),
                ],
              ),
            ),
            Positioned(
              left: 18,
              right: 86,
              bottom: 18,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    product.name,
                    style: Theme.of(context)
                        .textTheme
                        .headlineSmall
                        ?.copyWith(color: Colors.white),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${product.seller} | ${product.location} | ${product.views} views',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    product.description,
                    style: const TextStyle(color: Colors.white),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Text(
                        'GHS ${product.price}',
                        style: Theme.of(context)
                            .textTheme
                            .titleLarge
                            ?.copyWith(color: Colors.white),
                      ),
                      const Spacer(),
                      FilledButton.icon(
                        onPressed: () => showModalBottomSheet<void>(
                          context: context,
                          isScrollControlled: true,
                          builder: (_) => CheckoutSheet(product: product),
                        ),
                        icon: const Icon(Icons.lock),
                        label: const Text('Buy'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _categoryIcon(String category) {
    return switch (category) {
      'Fashion' => Icons.checkroom,
      'Beauty' => Icons.spa,
      'Electronics' => Icons.devices,
      _ => Icons.storefront,
    };
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        children: [
          CircleAvatar(
            backgroundColor: Colors.white.withValues(alpha: .22),
            foregroundColor: Colors.white,
            child: Icon(icon),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
