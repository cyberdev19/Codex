import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/feed_post_model.dart';
import '../models/feed_state.dart';
import '../services/feed_service.dart';

final feedServiceProvider = Provider<FeedService>((ref) {
  return FeedService();
});

final feedControllerProvider =
    AsyncNotifierProvider<FeedController, FeedState>(FeedController.new);

class FeedController extends AsyncNotifier<FeedState> {
  static const _paginationThreshold = 2;

  StreamSubscription<List<FeedPostModel>>? _realtimeSubscription;

  @override
  Future<FeedState> build() async {
    final service = ref.read(feedServiceProvider);
    ref.onDispose(() => _realtimeSubscription?.cancel());

    // Supabase realtime is used as an enhancement: the feed still works from
    // paginated queries, while live inserts can appear near the top without a
    // manual refresh when Supabase is configured.
    _realtimeSubscription ??= service.watchRecentVerifiedPosts().listen(
          _mergeRealtimePosts,
        );

    final posts = await service.fetchFeedPage(offset: 0);
    return FeedState(
      posts: posts,
      hasMore: posts.length == FeedService.pageSize,
    );
  }

  Future<void> refreshFeed() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(build);
  }

  Future<void> maybeLoadNextPage(int visibleIndex) async {
    final current = state.asData?.value;
    if (current == null ||
        current.isLoadingMore ||
        !current.hasMore ||
        visibleIndex < current.posts.length - _paginationThreshold) {
      return;
    }

    await _loadNextPage(current);
  }

  Future<void> likePost(FeedPostModel post) async {
    final nextLiked = !post.isLiked;
    final delta = nextLiked ? 1 : -1;
    _replacePost(
      post.copyWith(
        isLiked: nextLiked,
        likesCount: (post.likesCount + delta).clamp(0, 1 << 31).toInt(),
      ),
    );

    await ref.read(feedServiceProvider).toggleLike(post);
  }

  Future<void> savePost(FeedPostModel post) async {
    final nextSaved = !post.isSaved;
    final delta = nextSaved ? 1 : -1;
    _replacePost(
      post.copyWith(
        isSaved: nextSaved,
        savesCount: (post.savesCount + delta).clamp(0, 1 << 31).toInt(),
      ),
    );

    await ref.read(feedServiceProvider).toggleSave(post);
  }

  Future<void> reportPost(FeedPostModel post) async {
    await ref.read(feedServiceProvider).reportPost(
          postId: post.id,
          reason: 'buyer_report',
        );
  }

  Future<void> prependPost(FeedPostModel post) async {
    final current = state.asData?.value;
    if (current == null) {
      state = AsyncData(FeedState(posts: [post]));
      return;
    }

    state = AsyncData(current.copyWith(posts: [post, ...current.posts]));
  }

  Future<void> _loadNextPage(FeedState current) async {
    state = AsyncData(current.copyWith(isLoadingMore: true, clearError: true));

    try {
      final nextPosts = await ref.read(feedServiceProvider).fetchFeedPage(
            offset: current.posts.length,
          );

      state = AsyncData(
        current.copyWith(
          posts: [...current.posts, ...nextPosts],
          isLoadingMore: false,
          hasMore: nextPosts.length == FeedService.pageSize,
          clearError: true,
        ),
      );
    } catch (error) {
      state = AsyncData(
        current.copyWith(
          isLoadingMore: false,
          errorMessage: error.toString(),
        ),
      );
    }
  }

  void _replacePost(FeedPostModel updatedPost) {
    final current = state.asData?.value;
    if (current == null) {
      return;
    }

    state = AsyncData(
      current.copyWith(
        posts: [
          for (final post in current.posts)
            if (post.id == updatedPost.id) updatedPost else post,
        ],
      ),
    );
  }

  void _mergeRealtimePosts(List<FeedPostModel> realtimePosts) {
    final current = state.asData?.value;
    if (current == null || realtimePosts.isEmpty) {
      return;
    }

    final existingIds = current.posts.map((post) => post.id).toSet();
    final newPosts =
        realtimePosts.where((post) => !existingIds.contains(post.id));

    if (newPosts.isEmpty) {
      return;
    }

    state = AsyncData(
      current.copyWith(posts: [...newPosts, ...current.posts]),
    );
  }
}
