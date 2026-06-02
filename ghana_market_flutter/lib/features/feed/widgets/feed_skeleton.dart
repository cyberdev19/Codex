import 'package:flutter/material.dart';

class FeedSkeleton extends StatelessWidget {
  const FeedSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(color: Color(0xFFE8EEE9)),
      child: Stack(
        children: [
          Center(
            child: Icon(
              Icons.image_outlined,
              size: 92,
              color: Colors.black.withValues(alpha: .20),
            ),
          ),
          const Positioned(
            left: 18,
            right: 86,
            bottom: 28,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _SkeletonBar(widthFactor: .72, height: 24),
                SizedBox(height: 10),
                _SkeletonBar(widthFactor: .46, height: 16),
                SizedBox(height: 16),
                _SkeletonBar(widthFactor: .32, height: 32),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SkeletonBar extends StatelessWidget {
  const _SkeletonBar({required this.widthFactor, required this.height});

  final double widthFactor;
  final double height;

  @override
  Widget build(BuildContext context) {
    return FractionallySizedBox(
      widthFactor: widthFactor,
      alignment: Alignment.centerLeft,
      child: Container(
        height: height,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: .64),
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }
}
