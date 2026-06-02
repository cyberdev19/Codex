import 'package:flutter/material.dart';

class Product {
  const Product({
    required this.name,
    required this.seller,
    required this.location,
    required this.price,
    required this.views,
    required this.likes,
    required this.category,
    required this.description,
    required this.colors,
  });

  final String name;
  final String seller;
  final String location;
  final int price;
  final String views;
  final String likes;
  final String category;
  final String description;
  final List<Color> colors;
}
