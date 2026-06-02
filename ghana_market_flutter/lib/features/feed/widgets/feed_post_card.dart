import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../checkout/presentation/checkout_sheet.dart';
import '../controllers/feed_controller.dart';
import '../models/feed_post_model.dart';
import 'feed_action_rail.dart';
import 'feed_media_view.dart';
import 'verification_badge.dart';

class FeedPostCard extends ConsumerWidget {
  const FeedPostCard({
    super.key,
    required this.post,
    required this.isActive,
    required this.shouldPreload,
  });

  final FeedPostModel post;
  final bool isActive;
  final bool shouldPreload;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Stack(
      fit: StackFit.expand,
      children: [
        FeedMediaView(
          mediaUrl: post.mediaUrl,
          mediaType: post.mediaType,
          isActive: isActive,
          shouldPreload: shouldPreload,
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.black.withValues(alpha: .12),
                Colors.black.withValues(alpha: .74),
              ],
            ),
          ),
        ),
        Positioned(
          right: 12,
          bottom: 112,
          child: FeedActionRail(
            post: post,
            onLike: () =>
                ref.read(feedControllerProvider.notifier).likePost(post),
            onSave: () =>
                ref.read(feedControllerProvider.notifier).savePost(post),
            onShare: () => _showSnack(context, 'Product link ready to share.'),
            onReport: () async {
              await ref.read(feedControllerProvider.notifier).reportPost(post);
              if (context.mounted) {
                _showSnack(context, 'Thanks. This post has been reported.');
              }
            },
          ),
        ),
        Positioned(
          left: 18,
          right: 86,
          bottom: 18,
          child: _FeedProductDetails(post: post),
        ),
      ],
    );
  }

  void _showSnack(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }
}

class _FeedProductDetails extends StatelessWidget {
  const _FeedProductDetails({required this.post});

  final FeedPostModel post;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Flexible(
              child: Text(
                post.seller.name,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: 6),
            VerificationBadge(verified: post.seller.isVerified),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          post.product.name,
          style: Theme.of(context)
              .textTheme
              .headlineSmall
              ?.copyWith(color: Colors.white),
        ),
        const SizedBox(height: 6),
        Text(
          '${post.product.location} | Trust ${post.seller.trustScore.round()}%',
          style: const TextStyle(color: Colors.white),
        ),
        if (post.caption.trim().isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(
            post.caption,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Colors.white),
          ),
        ],
        const SizedBox(height: 12),
        Row(
          children: [
            Text(
              'GHS ${post.priceSnapshot}',
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(color: Colors.white),
            ),
            const Spacer(),
            OutlinedButton.icon(
              onPressed: () => _showChatNotice(context),
              icon: const Icon(Icons.chat_bubble_outline),
              label: const Text('Chat'),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white,
                side: const BorderSide(color: Colors.white),
              ),
            ),
            const SizedBox(width: 8),
            FilledButton.icon(
              onPressed: () => showModalBottomSheet<void>(
                context: context,
                isScrollControlled: true,
                builder: (_) => CheckoutSheet(product: post.product),
              ),
              icon: const Icon(Icons.lock),
              label: const Text('Buy'),
            ),
          ],
        ),
      ],
    );
  }

  void _showChatNotice(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Opening chat with ${post.seller.name}.')),
    );
  }
}
