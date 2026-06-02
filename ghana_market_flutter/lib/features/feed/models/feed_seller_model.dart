class FeedSellerModel {
  const FeedSellerModel({
    required this.id,
    required this.name,
    required this.isVerified,
    required this.trustScore,
  });

  final String id;
  final String name;
  final bool isVerified;
  final double trustScore;
}
