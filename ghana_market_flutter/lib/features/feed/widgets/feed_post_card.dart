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
    return LayoutBuilder(
      builder: (context, constraints) {
        final compactHeight = constraints.maxHeight < 680;
        final compactWidth = constraints.maxWidth < 380;
        final compact = compactHeight || compactWidth;
        final detailsRight = compactWidth ? 72.0 : 86.0;
        final detailsBottom = compact ? 12.0 : 18.0;
        final railBottom = compact ? 92.0 : 112.0;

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
                    Colors.black.withValues(alpha: .78),
                  ],
                ),
              ),
            ),
            Positioned(
              right: compact ? 8 : 12,
              bottom: railBottom,
              child: FeedActionRail(
                post: post,
                onLike: () =>
                    ref.read(feedControllerProvider.notifier).likePost(post),
                onSave: () =>
                    ref.read(feedControllerProvider.notifier).savePost(post),
                onShare: () =>
                    _showSnack(context, 'Product link ready to share.'),
                onReport: () async {
                  await ref
                      .read(feedControllerProvider.notifier)
                      .reportPost(post);
                  if (context.mounted) {
                    _showSnack(context, 'Thanks. This post has been reported.');
                  }
                },
              ),
            ),
            Positioned(
              left: compact ? 14 : 18,
              right: detailsRight,
              bottom: detailsBottom,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: constraints.maxHeight * (compact ? .48 : .42),
                ),
                child: SingleChildScrollView(
                  physics: const NeverScrollableScrollPhysics(),
                  child: _FeedProductDetails(post: post, compact: compact),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showSnack(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }
}

class _FeedProductDetails extends StatelessWidget {
  const _FeedProductDetails({required this.post, required this.compact});

  final FeedPostModel post;
  final bool compact;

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
          maxLines: compact ? 1 : 2,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context)
              .textTheme
              .headlineSmall
              ?.copyWith(color: Colors.white, fontSize: compact ? 21 : null),
        ),
        SizedBox(height: compact ? 4 : 6),
        Text(
          '${post.product.location} | Trust ${post.seller.trustScore.round()}%',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: Colors.white),
        ),
        if (!compact && post.caption.trim().isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(
            post.caption,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Colors.white),
          ),
        ],
        SizedBox(height: compact ? 8 : 12),
        LayoutBuilder(
          builder: (context, constraints) {
            final stackActions = constraints.maxWidth < 300;

            final price = Text(
              'GHS ${post.priceSnapshot}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: Colors.white,
                    fontSize: compact ? 18 : null,
                  ),
            );

            final actions = Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _showChatNotice(context),
                    icon: const Icon(Icons.chat_bubble_outline),
                    label: const Text('Chat', overflow: TextOverflow.ellipsis),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: Colors.white),
                      visualDensity: compact
                          ? VisualDensity.compact
                          : VisualDensity.standard,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () => showModalBottomSheet<void>(
                      context: context,
                      isScrollControlled: true,
                      builder: (_) => CheckoutSheet(product: post.product),
                    ),
                    icon: const Icon(Icons.lock),
                    label: const Text('Buy', overflow: TextOverflow.ellipsis),
                    style: FilledButton.styleFrom(
                      visualDensity: compact
                          ? VisualDensity.compact
                          : VisualDensity.standard,
                    ),
                  ),
                ),
              ],
            );

            if (stackActions) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  price,
                  const SizedBox(height: 8),
                  actions,
                ],
              );
            }

            return Row(
              children: [
                Expanded(child: price),
                const SizedBox(width: 10),
                Flexible(flex: 2, child: actions),
              ],
            );
          },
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
