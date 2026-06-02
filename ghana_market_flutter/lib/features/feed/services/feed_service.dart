import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/data/sample_products.dart';
import '../../../core/models/product.dart';
import '../../../core/services/supabase_backend_service.dart';
import '../models/feed_media_type.dart';
import '../models/feed_post_model.dart';
import '../models/feed_seller_model.dart';
import '../models/upload_feed_post_request.dart';
import 'feed_policy.dart';

class FeedService {
  FeedService({SupabaseBackendService? supabaseBackendService})
      : _supabaseBackendService =
            supabaseBackendService ?? SupabaseBackendService();

  static const pageSize = 8;
  static const _postsTable = 'feed_posts';
  static const _productsTable = 'products';
  static const _feedMediaBucket = 'feed-media';

  final SupabaseBackendService _supabaseBackendService;
  final List<FeedPostModel> _demoPosts = _buildDemoPosts();

  SupabaseClient? get _client => _supabaseBackendService.client;

  Future<List<FeedPostModel>> fetchFeedPage({
    required int offset,
    int limit = pageSize,
  }) async {
    final client = _client;
    if (client == null) {
      return _rankPosts(_demoPosts).skip(offset).take(limit).toList();
    }

    final rows = await client
        .from(_postsTable)
        .select()
        .eq('is_flagged', false)
        .order('seller_verified_snapshot', ascending: false)
        .order('ranking_score', ascending: false)
        .order('created_at', ascending: false)
        .range(offset, offset + limit - 1);

    return (rows as List<dynamic>)
        .cast<Map<String, dynamic>>()
        .map(FeedPostModel.fromSupabase)
        .toList();
  }

  Stream<List<FeedPostModel>> watchRecentVerifiedPosts() {
    final client = _client;
    if (client == null) {
      return const Stream.empty();
    }

    return client
        .from(_postsTable)
        .stream(primaryKey: ['id'])
        .order('created_at', ascending: false)
        .limit(FeedService.pageSize)
        .map((rows) {
          return rows
              .cast<Map<String, dynamic>>()
              .where((row) {
                return row['is_flagged'] == false &&
                    row['seller_verified_snapshot'] == true;
              })
              .map(FeedPostModel.fromSupabase)
              .toList();
        });
  }

  Future<List<Product>> fetchSellerProducts(String sellerId) async {
    final client = _client;
    if (client == null) {
      return sampleProducts.where((product) => product.sellerVerified).toList();
    }

    final rows = await client
        .from(_productsTable)
        .select()
        .eq('seller_id', sellerId)
        .eq('is_active', true)
        .order('title');

    return (rows as List<dynamic>).cast<Map<String, dynamic>>().map((row) {
      return Product(
        id: row['id'] as String,
        name: (row['title'] ?? 'Product listing') as String,
        sellerId: row['seller_id'] as String,
        seller: (row['seller_name'] ?? 'Seller') as String,
        sellerVerified: (row['seller_verified'] ?? false) as bool,
        sellerTrustScore: _doubleFrom(row['seller_trust_score']),
        location: (row['location'] ?? 'Ghana') as String,
        price: _intFrom(row['price']),
        views: '0',
        likes: '0',
        category: (row['category'] ?? 'Marketplace') as String,
        description: (row['description'] ?? '') as String,
        colors: const [],
      );
    }).toList();
  }

  Future<String> uploadMedia({
    required XFile file,
    required FeedMediaType mediaType,
    required String sellerId,
  }) async {
    final client = _client;
    if (client == null) {
      // In demo mode the local path is enough for the UI to preview selected
      // images. Real upload URLs are produced by Supabase storage below.
      return file.path;
    }

    final bytes = await file.readAsBytes();
    final extension = _extensionFor(file.name, mediaType);
    final path =
        '$sellerId/${DateTime.now().millisecondsSinceEpoch}.$extension';

    await client.storage.from(_feedMediaBucket).uploadBinary(
          path,
          Uint8List.fromList(bytes),
          fileOptions: FileOptions(
            upsert: false,
            contentType:
                mediaType == FeedMediaType.video ? 'video/mp4' : 'image/jpeg',
          ),
        );

    return client.storage.from(_feedMediaBucket).getPublicUrl(path);
  }

  Future<FeedPostModel> createPost(UploadFeedPostRequest request) async {
    FeedPolicy.validatePostRequest(request);

    final client = _client;
    if (client == null) {
      final product = sampleProducts.firstWhere(
        (item) => item.id == request.productId,
        orElse: () => throw const FeedPolicyException(
          'Selected product does not exist.',
        ),
      );

      if (!product.sellerVerified) {
        throw const FeedPolicyException('Only verified sellers can post.');
      }

      final post = _postFromProduct(
        id: 'demo_${DateTime.now().microsecondsSinceEpoch}',
        product: product,
        mediaUrl: request.mediaUrl,
        mediaType: request.mediaType,
        caption: request.caption,
        createdAt: DateTime.now(),
      );
      _demoPosts.insert(0, post);
      return post;
    }

    final product = await _fetchVerifiedProductForSeller(
      client: client,
      productId: request.productId,
      sellerId: request.sellerId,
    );

    await _preventDuplicateProductSpam(
      client: client,
      productId: request.productId,
      sellerId: request.sellerId,
    );

    final inserted = await client
        .from(_postsTable)
        .insert({
          'product_id': product.id,
          'seller_id': product.sellerId,
          'media_url': request.mediaUrl,
          'media_type': request.mediaType.storageValue,
          'caption': request.caption.trim(),
          'price_snapshot': product.price,
          'product_title_snapshot': product.name,
          'product_location_snapshot': product.location,
          'product_category_snapshot': product.category,
          'seller_name_snapshot': product.seller,
          'seller_verified_snapshot': product.sellerVerified,
          'seller_trust_score_snapshot': product.sellerTrustScore,
          'ranking_score': _rankingScore(
            likes: 0,
            saves: 0,
            createdAt: DateTime.now(),
            sellerVerified: product.sellerVerified,
            trustScore: product.sellerTrustScore,
          ),
        })
        .select()
        .single();

    return FeedPostModel.fromSupabase(inserted);
  }

  Future<void> toggleLike(FeedPostModel post) async {
    final client = _client;
    if (client == null) {
      return;
    }

    await client.rpc('toggle_feed_post_like', params: {'post_id': post.id});
  }

  Future<void> toggleSave(FeedPostModel post) async {
    final client = _client;
    if (client == null) {
      return;
    }

    await client.rpc('toggle_feed_post_save', params: {'post_id': post.id});
  }

  Future<void> reportPost({
    required String postId,
    required String reason,
  }) async {
    final client = _client;
    if (client == null) {
      return;
    }

    await client.from('feed_post_reports').insert({
      'post_id': postId,
      'reason': reason,
    });
  }

  Future<Product> _fetchVerifiedProductForSeller({
    required SupabaseClient client,
    required String productId,
    required String sellerId,
  }) async {
    final row = await client
        .from(_productsTable)
        .select()
        .eq('id', productId)
        .eq('seller_id', sellerId)
        .eq('is_active', true)
        .maybeSingle();

    if (row == null) {
      throw const FeedPolicyException('Selected product does not exist.');
    }

    final isVerified = (row['seller_verified'] ?? false) as bool;
    if (!isVerified) {
      throw const FeedPolicyException('Only verified sellers can post.');
    }

    return Product(
      id: row['id'] as String,
      name: (row['title'] ?? 'Product listing') as String,
      sellerId: row['seller_id'] as String,
      seller: (row['seller_name'] ?? 'Seller') as String,
      sellerVerified: isVerified,
      sellerTrustScore: _doubleFrom(row['seller_trust_score']),
      location: (row['location'] ?? 'Ghana') as String,
      price: _intFrom(row['price']),
      views: '0',
      likes: '0',
      category: (row['category'] ?? 'Marketplace') as String,
      description: (row['description'] ?? '') as String,
      colors: const [],
    );
  }

  Future<void> _preventDuplicateProductSpam({
    required SupabaseClient client,
    required String productId,
    required String sellerId,
  }) async {
    final recentDuplicate = await client
        .from(_postsTable)
        .select('id')
        .eq('product_id', productId)
        .eq('seller_id', sellerId)
        .gte(
          'created_at',
          DateTime.now()
              .subtract(const Duration(hours: 24))
              .toUtc()
              .toIso8601String(),
        )
        .limit(1)
        .maybeSingle();

    if (recentDuplicate != null) {
      throw const FeedPolicyException(
        'This product was already posted recently.',
      );
    }
  }

  List<FeedPostModel> _rankPosts(List<FeedPostModel> posts) {
    final ranked = [...posts];
    ranked.sort((a, b) {
      return _rankingScoreForPost(b).compareTo(_rankingScoreForPost(a));
    });
    return ranked;
  }

  double _rankingScoreForPost(FeedPostModel post) {
    return _rankingScore(
      likes: post.likesCount,
      saves: post.savesCount,
      createdAt: post.createdAt,
      sellerVerified: post.seller.isVerified,
      trustScore: post.seller.trustScore,
    );
  }

  double _rankingScore({
    required int likes,
    required int saves,
    required DateTime createdAt,
    required bool sellerVerified,
    required double trustScore,
  }) {
    final ageHours =
        DateTime.now().difference(createdAt).inHours.clamp(0, 720).toDouble();
    final recencyScore = 120 - (ageHours * .25);
    final engagementScore = likes + (saves * 2);
    final verificationBoost = sellerVerified ? 120 : -160;
    final trustBoost = trustScore.clamp(0, 100);

    return verificationBoost + trustBoost + engagementScore + recencyScore;
  }

  String _extensionFor(String fileName, FeedMediaType mediaType) {
    final parts = fileName.split('.');
    if (parts.length > 1) {
      return parts.last.toLowerCase();
    }

    return mediaType == FeedMediaType.video ? 'mp4' : 'jpg';
  }

  static List<FeedPostModel> _buildDemoPosts() {
    final now = DateTime.now();
    return [
      _postFromProduct(
        id: 'feed_demo_1',
        product: sampleProducts[0],
        mediaUrl:
            'https://flutter.github.io/assets-for-api-docs/assets/videos/bee.mp4',
        mediaType: FeedMediaType.video,
        caption: 'Kente jacket ready for same-week dispatch from Kumasi.',
        createdAt: now.subtract(const Duration(minutes: 16)),
        likes: 48,
        saves: 22,
      ),
      _postFromProduct(
        id: 'feed_demo_2',
        product: sampleProducts[1],
        mediaUrl:
            'https://images.unsplash.com/photo-1608571423902-eed4a5ad8108?auto=format&fit=crop&w=1000&q=80',
        mediaType: FeedMediaType.image,
        caption: 'Raw shea set packed by a verified Tamale seller.',
        createdAt: now.subtract(const Duration(hours: 2)),
        likes: 29,
        saves: 17,
      ),
      _postFromProduct(
        id: 'feed_demo_3',
        product: sampleProducts[2],
        mediaUrl:
            'https://images.unsplash.com/photo-1609091839311-d5365f9ff1c5?auto=format&fit=crop&w=1000&q=80',
        mediaType: FeedMediaType.image,
        caption: 'Solar power bank with warranty from Circle Gadgets.',
        createdAt: now.subtract(const Duration(hours: 5)),
        likes: 64,
        saves: 31,
      ),
    ];
  }

  static FeedPostModel _postFromProduct({
    required String id,
    required Product product,
    required String mediaUrl,
    required FeedMediaType mediaType,
    required String caption,
    required DateTime createdAt,
    int likes = 0,
    int saves = 0,
  }) {
    final seller = FeedSellerModel(
      id: product.sellerId,
      name: product.seller,
      isVerified: product.sellerVerified,
      trustScore: product.sellerTrustScore,
    );

    return FeedPostModel(
      id: id,
      productId: product.id,
      sellerId: product.sellerId,
      mediaUrl: mediaUrl,
      mediaType: mediaType,
      caption: caption,
      priceSnapshot: product.price,
      createdAt: createdAt,
      likesCount: likes,
      savesCount: saves,
      product: product,
      seller: seller,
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
}
