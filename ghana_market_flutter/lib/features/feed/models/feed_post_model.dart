import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/models/product.dart';
import 'feed_media_type.dart';
import 'feed_seller_model.dart';

class FeedPostModel {
  const FeedPostModel({
    required this.id,
    required this.productId,
    required this.sellerId,
    required this.mediaUrl,
    required this.mediaType,
    required this.caption,
    required this.priceSnapshot,
    required this.createdAt,
    required this.likesCount,
    required this.savesCount,
    required this.product,
    required this.seller,
    this.isSaved = false,
    this.isLiked = false,
  });

  final String id;
  final String productId;
  final String sellerId;
  final String mediaUrl;
  final FeedMediaType mediaType;
  final String caption;
  final int priceSnapshot;
  final DateTime createdAt;
  final int likesCount;
  final int savesCount;
  final Product product;
  final FeedSellerModel seller;
  final bool isSaved;
  final bool isLiked;

  factory FeedPostModel.fromSupabase(Map<String, dynamic> row) {
    final seller = FeedSellerModel(
      id: row['seller_id'] as String,
      name: (row['seller_name_snapshot'] ?? 'Verified seller') as String,
      isVerified: (row['seller_verified_snapshot'] ?? false) as bool,
      trustScore: _doubleFrom(row['seller_trust_score_snapshot']),
    );

    final product = Product(
      id: row['product_id'] as String,
      name: (row['product_title_snapshot'] ?? 'Product listing') as String,
      sellerId: seller.id,
      seller: seller.name,
      sellerVerified: seller.isVerified,
      sellerTrustScore: seller.trustScore,
      location: (row['product_location_snapshot'] ?? 'Ghana') as String,
      price: _intFrom(row['price_snapshot']),
      views: '0',
      likes: '${_intFrom(row['likes_count'])}',
      category: (row['product_category_snapshot'] ?? 'Marketplace') as String,
      description: (row['caption'] ?? '') as String,
      colors: const [],
    );

    return FeedPostModel(
      id: row['id'] as String,
      productId: row['product_id'] as String,
      sellerId: row['seller_id'] as String,
      mediaUrl: row['media_url'] as String,
      mediaType: FeedMediaType.fromStorage(row['media_type'] as String),
      caption: (row['caption'] ?? '') as String,
      priceSnapshot: _intFrom(row['price_snapshot']),
      createdAt: _dateTimeFrom(row['created_at']),
      likesCount: _intFrom(row['likes_count']),
      savesCount: _intFrom(row['saves_count']),
      product: product,
      seller: seller,
      isSaved: (row['is_saved'] ?? false) as bool,
      isLiked: (row['is_liked'] ?? false) as bool,
    );
  }

  FeedPostModel copyWith({
    int? likesCount,
    int? savesCount,
    bool? isLiked,
    bool? isSaved,
  }) {
    return FeedPostModel(
      id: id,
      productId: productId,
      sellerId: sellerId,
      mediaUrl: mediaUrl,
      mediaType: mediaType,
      caption: caption,
      priceSnapshot: priceSnapshot,
      createdAt: createdAt,
      likesCount: likesCount ?? this.likesCount,
      savesCount: savesCount ?? this.savesCount,
      product: product,
      seller: seller,
      isLiked: isLiked ?? this.isLiked,
      isSaved: isSaved ?? this.isSaved,
    );
  }

  static int _intFrom(Object? value) {
    if (value is int) {
      return value;
    }

    if (value is num) {
      return value.round();
    }

    return int.tryParse('$value') ?? 0;
  }

  static double _doubleFrom(Object? value) {
    if (value is double) {
      return value;
    }

    if (value is num) {
      return value.toDouble();
    }

    return double.tryParse('$value') ?? 0;
  }

  static DateTime _dateTimeFrom(Object? value) {
    if (value is Timestamp) {
      return value.toDate();
    }

    if (value is DateTime) {
      return value;
    }

    if (value is String) {
      return DateTime.tryParse(value) ?? DateTime.now();
    }

    return DateTime.now();
  }
}
