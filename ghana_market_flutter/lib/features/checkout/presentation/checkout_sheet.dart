import 'package:flutter/material.dart';

import '../../../core/models/product.dart';

class CheckoutSheet extends StatefulWidget {
  const CheckoutSheet({super.key, required this.product});

  final Product product;

  @override
  State<CheckoutSheet> createState() => _CheckoutSheetState();
}

class _CheckoutSheetState extends State<CheckoutSheet> {
  int step = 0;

  @override
  Widget build(BuildContext context) {
    final steps = [
      'Funds held',
      'Seller ships',
      'Buyer confirms',
      'Seller paid'
    ];

    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        18,
        20,
        MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Escrow checkout',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const Spacer(),
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            widget.product.name,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 6),
          Text(
            'Pay GHS ${widget.product.price} now. The seller receives funds only after delivery confirmation.',
          ),
          const SizedBox(height: 18),
          ...List.generate(steps.length, (index) {
            final active = index <= step;
            return ListTile(
              contentPadding: EdgeInsets.zero,
              leading: CircleAvatar(
                backgroundColor: active
                    ? Theme.of(context).colorScheme.primary
                    : Colors.black12,
                foregroundColor: active ? Colors.white : Colors.black54,
                child: Icon(active ? Icons.check : Icons.lock_outline),
              ),
              title: Text(steps[index]),
              subtitle: Text(_stepCaption(index)),
            );
          }),
          const SizedBox(height: 10),
          FilledButton.icon(
            onPressed: () {
              if (step < steps.length - 1) {
                setState(() => step++);
              }
            },
            icon: const Icon(Icons.account_balance_wallet),
            label: Text(
              step == 0 ? 'Pay with mobile money' : 'Advance demo status',
            ),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.support_agent),
            label: const Text('Open dispute center'),
          ),
        ],
      ),
    );
  }

  String _stepCaption(int index) {
    return switch (index) {
      0 => 'Escrow protects both buyer and seller.',
      1 => 'Tracking is shared in chat when dispatch begins.',
      2 => 'Buyer can approve, request help, or raise a dispute.',
      _ => 'Funds are released after confirmation.',
    };
  }
}
