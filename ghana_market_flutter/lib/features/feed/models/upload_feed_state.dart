import 'package:image_picker/image_picker.dart';

import '../../../core/models/product.dart';
import 'feed_media_type.dart';

class UploadFeedState {
  const UploadFeedState({
    this.products = const [],
    this.selectedProduct,
    this.mediaFile,
    this.mediaType,
    this.caption = '',
    this.isSubmitting = false,
    this.errorMessage,
  });

  final List<Product> products;
  final Product? selectedProduct;
  final XFile? mediaFile;
  final FeedMediaType? mediaType;
  final String caption;
  final bool isSubmitting;
  final String? errorMessage;

  bool get canSubmit =>
      selectedProduct != null && mediaFile != null && mediaType != null;

  UploadFeedState copyWith({
    List<Product>? products,
    Product? selectedProduct,
    XFile? mediaFile,
    FeedMediaType? mediaType,
    String? caption,
    bool? isSubmitting,
    String? errorMessage,
    bool clearError = false,
  }) {
    return UploadFeedState(
      products: products ?? this.products,
      selectedProduct: selectedProduct ?? this.selectedProduct,
      mediaFile: mediaFile ?? this.mediaFile,
      mediaType: mediaType ?? this.mediaType,
      caption: caption ?? this.caption,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }
}
