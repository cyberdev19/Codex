import 'package:flutter/material.dart';

import '../models/product.dart';

const sampleProducts = [
  Product(
    id: 'product_kente_jacket',
    name: 'Kente Streetwear Jacket',
    sellerId: 'seller_akosua_styles',
    seller: 'Akosua Styles',
    sellerVerified: true,
    sellerTrustScore: 94,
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
    id: 'product_shea_set',
    name: 'Shea Butter Body Set',
    sellerId: 'seller_tamale_naturals',
    seller: 'Tamale Naturals',
    sellerVerified: true,
    sellerTrustScore: 91,
    location: 'Tamale',
    price: 118,
    views: '14.9k',
    likes: '3.8k',
    category: 'Beauty',
    description: 'Raw shea, black soap, and baobab oil packed for gifting.',
    colors: [Color(0xFF8E5A2A), Color(0xFFFFD166), Color(0xFFFAF3DD)],
  ),
  Product(
    id: 'product_solar_power_bank',
    name: 'Solar Power Bank 30k',
    sellerId: 'seller_circle_gadgets',
    seller: 'Circle Gadgets',
    sellerVerified: true,
    sellerTrustScore: 88,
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
