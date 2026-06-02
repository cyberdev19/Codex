import 'package:flutter/material.dart';

import '../../../core/models/product.dart';
import 'product_video_card.dart';

class ProductVideoFeed extends StatelessWidget {
  const ProductVideoFeed({
    super.key,
    required this.title,
    required this.products,
    this.following = false,
  });

  final String title;
  final List<Product> products;
  final bool following;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Row(
            children: [
              Text(title, style: Theme.of(context).textTheme.headlineSmall),
              const Spacer(),
              IconButton.filledTonal(
                onPressed: () {},
                icon: const Icon(Icons.search),
                tooltip: 'Search products',
              ),
              const SizedBox(width: 8),
              IconButton.filledTonal(
                onPressed: () {},
                icon: const Icon(Icons.shopping_bag_outlined),
                tooltip: 'Orders',
              ),
            ],
          ),
        ),
        Expanded(
          child: PageView.builder(
            scrollDirection: Axis.vertical,
            itemCount: products.length,
            itemBuilder: (context, index) {
              return ProductVideoCard(
                product: products[index],
                following: following,
              );
            },
          ),
        ),
      ],
    );
  }
}
