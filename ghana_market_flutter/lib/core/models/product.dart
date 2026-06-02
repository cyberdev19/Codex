import 'package:flutter/material.dart';

class Product {
  const Product({
    required this.id,
    required this.name,
    required this.sellerId,
    required this.seller,
    required this.sellerVerified,
    required this.sellerTrustScore,
    required this.location,
    required this.price,
    required this.views,
    required this.likes,
    required this.category,
    required this.description,
    required this.colors,
  });

  final String id;
  final String name;
  final String sellerId;
  final String seller;
  final bool sellerVerified;
  final double sellerTrustScore;
  final String location;
  final int price;
  final String views;
  final String likes;
  final String category;
  final String description;
  final List<Color> colors;

  Product copyWith({
    String? id,
    String? name,
    String? sellerId,
    String? seller,
    bool? sellerVerified,
    double? sellerTrustScore,
    String? location,
    int? price,
    String? views,
    String? likes,
    String? category,
    String? description,
    List<Color>? colors,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      sellerId: sellerId ?? this.sellerId,
      seller: seller ?? this.seller,
      sellerVerified: sellerVerified ?? this.sellerVerified,
      sellerTrustScore: sellerTrustScore ?? this.sellerTrustScore,
      location: location ?? this.location,
      price: price ?? this.price,
      views: views ?? this.views,
      likes: likes ?? this.likes,
      category: category ?? this.category,
      description: description ?? this.description,
      colors: colors ?? this.colors,
    );
  }
}
