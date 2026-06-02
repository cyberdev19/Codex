import 'package:flutter/material.dart';

import '../models/product.dart';

const sampleProducts = [
  Product(
    name: 'Kente Streetwear Jacket',
    seller: 'Akosua Styles',
    location: 'Adum, Kumasi',
    price: 420,
    views: '28.4k',
    likes: '6.1k',
    category: 'Fashion',
    description:
        'Hand-finished kente panels, lined pockets, and same-week dispatch.',
    colors: [Color(0xFF151515), Color(0xFFF2B705), Color(0xFFDA1E28)],
  ),
  Product(
    name: 'Shea Butter Body Set',
    seller: 'Tamale Naturals',
    location: 'Tamale',
    price: 118,
    views: '14.9k',
    likes: '3.8k',
    category: 'Beauty',
    description: 'Raw shea, black soap, and baobab oil packed for gifting.',
    colors: [Color(0xFF8E5A2A), Color(0xFFFFD166), Color(0xFFFAF3DD)],
  ),
  Product(
    name: 'Solar Power Bank 30k',
    seller: 'Circle Gadgets',
    location: 'Circle, Accra',
    price: 310,
    views: '42.7k',
    likes: '9.3k',
    category: 'Electronics',
    description:
        'Fast-charge ports, torch, solar trickle charging, and warranty.',
    colors: [Color(0xFF101820), Color(0xFF0F8A5F), Color(0xFFF8FAF7)],
  ),
];
