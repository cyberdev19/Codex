import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/models/product.dart';
import '../../auth/controllers/auth_controller.dart';
import '../models/feed_media_type.dart';
import '../models/feed_post_model.dart';
import '../models/upload_feed_post_request.dart';
import '../models/upload_feed_state.dart';
import 'feed_controller.dart';

final uploadFeedControllerProvider =
    AsyncNotifierProvider<UploadFeedController, UploadFeedState>(
  UploadFeedController.new,
);

class UploadFeedController extends AsyncNotifier<UploadFeedState> {
  final _picker = ImagePicker();

  @override
  Future<UploadFeedState> build() async {
    final user = await ref.watch(authStateProvider.future);
    final sellerId = user?.uid ?? '';
    final products = await ref.read(feedServiceProvider).fetchSellerProducts(
          sellerId,
        );

    return UploadFeedState(
      products: products,
      selectedProduct: products.isEmpty ? null : products.first,
    );
  }

  Future<void> pickImage() async {
    final file = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 88,
    );
    if (file == null) {
      return;
    }

    _update(
      (current) => current.copyWith(
        mediaFile: file,
        mediaType: FeedMediaType.image,
        clearError: true,
      ),
    );
  }

  Future<void> pickVideo() async {
    final file = await _picker.pickVideo(source: ImageSource.gallery);
    if (file == null) {
      return;
    }

    _update(
      (current) => current.copyWith(
        mediaFile: file,
        mediaType: FeedMediaType.video,
        clearError: true,
      ),
    );
  }

  void selectProduct(Product product) {
    _update((current) => current.copyWith(selectedProduct: product));
  }

  void updateCaption(String caption) {
    _update((current) => current.copyWith(caption: caption));
  }

  Future<Product?> createProduct({
    required String title,
    required String price,
    required String location,
    required String category,
    required String description,
  }) async {
    final current = state.asData?.value;
    final user = await ref.read(authStateProvider.future);
    if (current == null || user == null) {
      return null;
    }

    final parsedPrice = int.tryParse(price.trim());
    if (parsedPrice == null || parsedPrice <= 0) {
      _update(
        (draft) => draft.copyWith(
          errorMessage: 'Enter a valid product price.',
        ),
      );
      return null;
    }

    state = AsyncData(current.copyWith(isSubmitting: true, clearError: true));

    try {
      final product = await ref.read(feedServiceProvider).createProduct(
            sellerId: user.uid,
            sellerName: user.displayName ?? user.email ?? 'Seller',
            title: title,
            price: parsedPrice,
            location: location,
            category: category,
            description: description,
          );

      state = AsyncData(
        current.copyWith(
          products: [product, ...current.products],
          selectedProduct: product,
          isSubmitting: false,
          clearError: true,
        ),
      );
      return product;
    } catch (error) {
      state = AsyncData(
        current.copyWith(
          isSubmitting: false,
          errorMessage: error.toString(),
        ),
      );
      return null;
    }
  }

  Future<FeedPostModel?> submit() async {
    final current = state.asData?.value;
    if (current == null || !current.canSubmit) {
      _update(
        (draft) => draft.copyWith(
          errorMessage: 'Select a verified product and add media.',
        ),
      );
      return null;
    }

    state = AsyncData(current.copyWith(isSubmitting: true, clearError: true));

    try {
      final product = current.selectedProduct!;
      final mediaUrl = await ref.read(feedServiceProvider).uploadMedia(
            file: current.mediaFile!,
            mediaType: current.mediaType!,
            sellerId: product.sellerId,
          );
      final post = await ref.read(feedServiceProvider).createPost(
            UploadFeedPostRequest(
              productId: product.id,
              sellerId: product.sellerId,
              mediaUrl: mediaUrl,
              mediaType: current.mediaType!,
              caption: current.caption,
            ),
          );

      state =
          AsyncData(current.copyWith(isSubmitting: false, clearError: true));
      await ref.read(feedControllerProvider.notifier).prependPost(post);
      return post;
    } catch (error) {
      state = AsyncData(
        current.copyWith(
          isSubmitting: false,
          errorMessage: error.toString(),
        ),
      );
      return null;
    }
  }

  void _update(UploadFeedState Function(UploadFeedState current) transform) {
    final current = state.asData?.value;
    if (current == null) {
      return;
    }

    state = AsyncData(transform(current));
  }
}
