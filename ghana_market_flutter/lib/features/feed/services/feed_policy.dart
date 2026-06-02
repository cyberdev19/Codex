import '../models/upload_feed_post_request.dart';

class FeedPolicy {
  const FeedPolicy._();

  static void validatePostRequest(UploadFeedPostRequest request) {
    if (request.productId.trim().isEmpty) {
      throw const FeedPolicyException(
          'Every feed post must link to a product.');
    }

    if (request.sellerId.trim().isEmpty) {
      throw const FeedPolicyException('Every feed post must link to a seller.');
    }

    if (request.mediaUrl.trim().isEmpty) {
      throw const FeedPolicyException('Add a product image or video.');
    }
  }
}

class FeedPolicyException implements Exception {
  const FeedPolicyException(this.message);

  final String message;

  @override
  String toString() => message;
}
