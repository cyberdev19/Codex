import 'package:flutter/material.dart';

import '../models/feed_post_model.dart';

class FeedActionRail extends StatelessWidget {
  const FeedActionRail({
    super.key,
    required this.post,
    required this.onLike,
    required this.onSave,
    required this.onShare,
    required this.onReport,
  });

  final FeedPostModel post;
  final VoidCallback onLike;
  final VoidCallback onSave;
  final VoidCallback onShare;
  final VoidCallback onReport;

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).height < 680;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _RailButton(
          icon: post.isLiked ? Icons.favorite : Icons.favorite_border,
          label: '${post.likesCount}',
          onPressed: onLike,
          compact: compact,
        ),
        _RailButton(
          icon: post.isSaved ? Icons.bookmark : Icons.bookmark_border,
          label: '${post.savesCount}',
          onPressed: onSave,
          compact: compact,
        ),
        _RailButton(
          icon: Icons.ios_share,
          label: 'Share',
          onPressed: onShare,
          compact: compact,
        ),
        _RailButton(
          icon: Icons.flag_outlined,
          label: 'Report',
          onPressed: onReport,
          compact: compact,
        ),
      ],
    );
  }
}

class _RailButton extends StatelessWidget {
  const _RailButton({
    required this.icon,
    required this.label,
    required this.onPressed,
    required this.compact,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: compact ? 8 : 14),
      child: Column(
        children: [
          IconButton.filledTonal(
            onPressed: onPressed,
            icon: Icon(icon),
            color: Colors.white,
            style: IconButton.styleFrom(
              backgroundColor: Colors.black.withValues(alpha: .34),
              minimumSize: Size.square(compact ? 40 : 48),
              padding: EdgeInsets.all(compact ? 8 : 10),
            ),
          ),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
