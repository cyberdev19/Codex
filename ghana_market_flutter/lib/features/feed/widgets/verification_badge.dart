import 'package:flutter/material.dart';

class VerificationBadge extends StatelessWidget {
  const VerificationBadge({super.key, required this.verified});

  final bool verified;

  @override
  Widget build(BuildContext context) {
    if (!verified) {
      return const SizedBox.shrink();
    }

    return Tooltip(
      message: 'Verified seller',
      child: Icon(
        Icons.verified,
        size: 18,
        color: Theme.of(context).colorScheme.secondary,
      ),
    );
  }
}
