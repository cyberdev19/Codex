enum FeedMediaType {
  video,
  image;

  static FeedMediaType fromStorage(String value) {
    return switch (value) {
      'video' => FeedMediaType.video,
      'image' => FeedMediaType.image,
      _ => FeedMediaType.image,
    };
  }

  String get storageValue {
    return switch (this) {
      FeedMediaType.video => 'video',
      FeedMediaType.image => 'image',
    };
  }
}
