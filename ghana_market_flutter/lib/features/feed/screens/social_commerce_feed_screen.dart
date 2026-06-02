import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../controllers/feed_controller.dart';
import '../widgets/feed_post_card.dart';
import '../widgets/feed_skeleton.dart';
import 'upload_feed_post_screen.dart';

class SocialCommerceFeedScreen extends ConsumerStatefulWidget {
  const SocialCommerceFeedScreen({super.key});

  @override
  ConsumerState<SocialCommerceFeedScreen> createState() =>
      _SocialCommerceFeedScreenState();
}

class _SocialCommerceFeedScreenState
    extends ConsumerState<SocialCommerceFeedScreen> {
  final _pageController = PageController();
  int _activeIndex = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final feedState = ref.watch(feedControllerProvider);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text('Verified Feed'),
        actions: [
          IconButton.filledTonal(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const UploadFeedPostScreen(),
                ),
              );
            },
            icon: const Icon(Icons.add_a_photo_outlined),
            tooltip: 'Upload product post',
          ),
        ],
      ),
      body: feedState.when(
        loading: () => const FeedSkeleton(),
        error: (error, _) => _FeedErrorState(
          message: error.toString(),
          onRetry: () =>
              ref.read(feedControllerProvider.notifier).refreshFeed(),
        ),
        data: (state) {
          if (state.posts.isEmpty) {
            return _FeedEmptyState(
              onUpload: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const UploadFeedPostScreen(),
                  ),
                );
              },
            );
          }

          final itemCount = state.posts.length + (state.isLoadingMore ? 1 : 0);

          return PageView.builder(
            controller: _pageController,
            scrollDirection: Axis.vertical,
            allowImplicitScrolling: true,
            itemCount: itemCount,
            onPageChanged: (index) {
              setState(() => _activeIndex = index);
              ref
                  .read(feedControllerProvider.notifier)
                  .maybeLoadNextPage(index);
            },
            itemBuilder: (context, index) {
              if (index >= state.posts.length) {
                return const FeedSkeleton();
              }

              return FeedPostCard(
                post: state.posts[index],
                isActive: index == _activeIndex,
                shouldPreload: (index - _activeIndex).abs() <= 2,
              );
            },
          );
        },
      ),
    );
  }
}

class _FeedErrorState extends StatelessWidget {
  const _FeedErrorState({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 42),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}

class _FeedEmptyState extends StatelessWidget {
  const _FeedEmptyState({required this.onUpload});

  final VoidCallback onUpload;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.verified_outlined, size: 48),
            const SizedBox(height: 12),
            Text(
              'No verified product posts yet',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            const Text(
              'Upload a post from an existing verified product listing.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onUpload,
              icon: const Icon(Icons.add_a_photo_outlined),
              label: const Text('Create post'),
            ),
          ],
        ),
      ),
    );
  }
}
