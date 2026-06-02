import 'feed_media_type.dart';

class UploadFeedPostRequest {
  const UploadFeedPostRequest({
    required this.productId,
    required this.sellerId,
    required this.mediaUrl,
    required this.mediaType,
    required this.caption,
  });

  final String productId;
  final String sellerId;
  final String mediaUrl;
  final FeedMediaType mediaType;
  final String caption;
}
