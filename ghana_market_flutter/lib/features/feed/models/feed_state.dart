import 'feed_post_model.dart';

class FeedState {
  const FeedState({
    this.posts = const [],
    this.isLoadingMore = false,
    this.hasMore = true,
    this.errorMessage,
  });

  final List<FeedPostModel> posts;
  final bool isLoadingMore;
  final bool hasMore;
  final String? errorMessage;

  FeedState copyWith({
    List<FeedPostModel>? posts,
    bool? isLoadingMore,
    bool? hasMore,
    String? errorMessage,
    bool clearError = false,
  }) {
    return FeedState(
      posts: posts ?? this.posts,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      hasMore: hasMore ?? this.hasMore,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }
}
