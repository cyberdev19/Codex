import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/models/product.dart';
import '../../../core/services/backend_bootstrap.dart';
import '../../../core/services/supabase_backend_service.dart';
import '../models/feed_media_type.dart';
import '../models/feed_post_model.dart';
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

  SupabaseClient? get _client => _supabaseBackendService.client;
  FirebaseFirestore get _firestore => FirebaseFirestore.instance;
  FirebaseStorage get _storage => FirebaseStorage.instance;

  Future<List<FeedPostModel>> fetchFeedPage({
    required int offset,
    int limit = pageSize,
  }) async {
    if (BackendBootstrap.firebaseReady) {
      final snapshot = await _firestore
          .collection(_postsTable)
          .orderBy('created_at', descending: true)
          .limit(offset + limit)
          .get();

      return snapshot.docs
          .map(_feedPostFromFirestore)
          .where((post) => post != null)
          .cast<FeedPostModel>()
          .skip(offset)
          .take(limit)
          .toList();
    }

    final client = _client;
    if (client == null) {
      return const [];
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
    if (BackendBootstrap.firebaseReady) {
      return _firestore
          .collection(_postsTable)
          .orderBy('created_at', descending: true)
          .limit(FeedService.pageSize)
          .snapshots()
          .map((snapshot) {
        return snapshot.docs
            .map(_feedPostFromFirestore)
            .where((post) => post != null)
            .cast<FeedPostModel>()
            .toList();
      });
    }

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
    if (BackendBootstrap.firebaseReady) {
      final snapshot = await _firestore
          .collection(_productsTable)
          .where('seller_id', isEqualTo: sellerId)
          .where('is_active', isEqualTo: true)
          .get();

      final products = snapshot.docs.map(_productFromFirestore).toList();
      products.sort((a, b) => a.name.compareTo(b.name));
      return products;
    }

    final client = _client;
    if (client == null) {
      return const [];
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

  Future<Product> createProduct({
    required String sellerId,
    required String sellerName,
    required String title,
    required int price,
    required String location,
    required String category,
    required String description,
  }) async {
    if (!BackendBootstrap.firebaseReady) {
      throw const FeedPolicyException('Firebase is not configured yet.');
    }

    final trimmedTitle = title.trim();
    if (trimmedTitle.isEmpty) {
      throw const FeedPolicyException('Product name is required.');
    }

    if (price <= 0) {
      throw const FeedPolicyException('Enter a valid product price.');
    }

    final doc = _firestore.collection(_productsTable).doc();
    final now = FieldValue.serverTimestamp();
    final data = {
      'title': trimmedTitle,
      'seller_id': sellerId,
      'seller_name': sellerName.trim().isEmpty ? 'Seller' : sellerName.trim(),
      'seller_verified': true,
      'seller_trust_score': 80,
      'location': location.trim().isEmpty ? 'Ghana' : location.trim(),
      'price': price,
      'category': category.trim().isEmpty ? 'Marketplace' : category.trim(),
      'description': description.trim(),
      'is_active': true,
      'created_at': now,
      'updated_at': now,
    };

    await doc.set(data);
    return _productFromFirestoreMap(doc.id, data);
  }

  Future<String> uploadMedia({
    required XFile file,
    required FeedMediaType mediaType,
    required String sellerId,
  }) async {
    if (BackendBootstrap.firebaseReady) {
      final bytes = await file.readAsBytes();
      final extension = _extensionFor(file.name, mediaType);
      final path =
          'feed-media/$sellerId/${DateTime.now().millisecondsSinceEpoch}.$extension';
      final ref = _storage.ref(path);

      await ref.putData(
        Uint8List.fromList(bytes),
        SettableMetadata(
          contentType:
              mediaType == FeedMediaType.video ? 'video/mp4' : 'image/jpeg',
        ),
      );

      return ref.getDownloadURL();
    }

    final client = _client;
    if (client == null) {
      throw const FeedPolicyException(
          'No media storage backend is configured.');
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

    if (BackendBootstrap.firebaseReady) {
      final product = await _fetchFirebaseProductForSeller(
        productId: request.productId,
        sellerId: request.sellerId,
      );

      await _preventDuplicateFirebaseProductPost(
        productId: request.productId,
        sellerId: request.sellerId,
      );

      final doc = _firestore.collection(_postsTable).doc();
      final data = {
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
        'likes_count': 0,
        'saves_count': 0,
        'is_flagged': false,
        'created_at': FieldValue.serverTimestamp(),
        'ranking_score': _rankingScore(
          likes: 0,
          saves: 0,
          createdAt: DateTime.now(),
          sellerVerified: product.sellerVerified,
          trustScore: product.sellerTrustScore,
        ),
      };

      await doc.set(data);
      final saved = await doc.get();
      final post = _feedPostFromFirestore(saved);
      if (post == null) {
        throw const FeedPolicyException('Post was created but could not load.');
      }

      return post;
    }

    final client = _client;
    if (client == null) {
      throw const FeedPolicyException('No feed backend is configured.');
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
    if (BackendBootstrap.firebaseReady) {
      final delta = post.isLiked ? -1 : 1;
      await _firestore.collection(_postsTable).doc(post.id).update({
        'likes_count': FieldValue.increment(delta),
      });
      return;
    }

    final client = _client;
    if (client == null) {
      return;
    }

    await client.rpc('toggle_feed_post_like', params: {'post_id': post.id});
  }

  Future<void> toggleSave(FeedPostModel post) async {
    if (BackendBootstrap.firebaseReady) {
      final delta = post.isSaved ? -1 : 1;
      await _firestore.collection(_postsTable).doc(post.id).update({
        'saves_count': FieldValue.increment(delta),
      });
      return;
    }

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
    if (BackendBootstrap.firebaseReady) {
      await _firestore.collection('feed_post_reports').add({
        'post_id': postId,
        'reason': reason,
        'reporter_id': FirebaseAuth.instance.currentUser?.uid,
        'created_at': FieldValue.serverTimestamp(),
      });
      return;
    }

    final client = _client;
    if (client == null) {
      return;
    }

    await client.from('feed_post_reports').insert({
      'post_id': postId,
      'reason': reason,
    });
  }

  Product _productFromFirestore(
    QueryDocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    return _productFromFirestoreMap(doc.id, doc.data());
  }

  Product _productFromFirestoreMap(String id, Map<String, dynamic> row) {
    return Product(
      id: id,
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
  }

  FeedPostModel? _feedPostFromFirestore(
      DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data();
    if (data == null || data['is_flagged'] == true) {
      return null;
    }

    return FeedPostModel.fromSupabase({
      ...data,
      'id': doc.id,
      'is_liked': false,
      'is_saved': false,
    });
  }

  Future<Product> _fetchFirebaseProductForSeller({
    required String productId,
    required String sellerId,
  }) async {
    final doc =
        await _firestore.collection(_productsTable).doc(productId).get();
    final row = doc.data();

    if (!doc.exists || row == null || row['seller_id'] != sellerId) {
      throw const FeedPolicyException('Selected product does not exist.');
    }

    if (row['is_active'] != true) {
      throw const FeedPolicyException('Selected product is not active.');
    }

    return _productFromFirestoreMap(doc.id, row);
  }

  Future<void> _preventDuplicateFirebaseProductPost({
    required String productId,
    required String sellerId,
  }) async {
    final cutoff = DateTime.now().subtract(const Duration(hours: 24));
    final snapshot = await _firestore
        .collection(_postsTable)
        .where('seller_id', isEqualTo: sellerId)
        .limit(20)
        .get();

    final hasRecentDuplicate = snapshot.docs.any((doc) {
      final row = doc.data();
      final createdAt = row['created_at'];
      final createdDate = createdAt is Timestamp ? createdAt.toDate() : null;

      return row['product_id'] == productId &&
          createdDate != null &&
          createdDate.isAfter(cutoff);
    });

    if (hasRecentDuplicate) {
      throw const FeedPolicyException(
        'This product was already posted recently.',
      );
    }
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
