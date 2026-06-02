import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/product.dart';
import '../../../core/widgets/app_error_banner.dart';
import '../controllers/upload_feed_controller.dart';
import '../models/feed_media_type.dart';

class UploadFeedPostScreen extends ConsumerStatefulWidget {
  const UploadFeedPostScreen({super.key});

  @override
  ConsumerState<UploadFeedPostScreen> createState() =>
      _UploadFeedPostScreenState();
}

class _UploadFeedPostScreenState extends ConsumerState<UploadFeedPostScreen> {
  final _titleController = TextEditingController();
  final _priceController = TextEditingController();
  final _locationController = TextEditingController();
  final _categoryController = TextEditingController();
  final _descriptionController = TextEditingController();

  @override
  void dispose() {
    _titleController.dispose();
    _priceController.dispose();
    _locationController.dispose();
    _categoryController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final uploadState = ref.watch(uploadFeedControllerProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Upload product post')),
      body: uploadState.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => _UploadLoadError(message: error.toString()),
        data: (state) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const _TrustNotice(),
              const SizedBox(height: 14),
              _CreateProductPanel(
                titleController: _titleController,
                priceController: _priceController,
                locationController: _locationController,
                categoryController: _categoryController,
                descriptionController: _descriptionController,
                loading: state.isSubmitting,
                onCreate: _createProduct,
              ),
              const SizedBox(height: 14),
              if (state.errorMessage != null) ...[
                AppErrorBanner(message: state.errorMessage!),
                const SizedBox(height: 14),
              ],
              if (state.products.isEmpty)
                const _NoProductsNotice()
              else
                DropdownButtonFormField<Product>(
                  initialValue: state.selectedProduct,
                  items: state.products.map((product) {
                    return DropdownMenuItem<Product>(
                      value: product,
                      child: Text(
                        product.name,
                        overflow: TextOverflow.ellipsis,
                      ),
                    );
                  }).toList(),
                  onChanged: state.isSubmitting
                      ? null
                      : (product) {
                          if (product != null) {
                            ref
                                .read(uploadFeedControllerProvider.notifier)
                                .selectProduct(product);
                          }
                        },
                  decoration: const InputDecoration(
                    labelText: 'Product listing',
                    prefixIcon: Icon(Icons.inventory_2_outlined),
                  ),
                ),
              const SizedBox(height: 12),
              if (state.selectedProduct != null)
                _SelectedProductSummary(product: state.selectedProduct!),
              const SizedBox(height: 12),
              _MediaPickerPanel(
                mediaName: state.mediaFile?.name,
                mediaType: state.mediaType,
                onPickImage: () {
                  ref.read(uploadFeedControllerProvider.notifier).pickImage();
                },
                onPickVideo: () {
                  ref.read(uploadFeedControllerProvider.notifier).pickVideo();
                },
              ),
              const SizedBox(height: 12),
              TextField(
                minLines: 3,
                maxLines: 4,
                onChanged: (value) {
                  ref
                      .read(uploadFeedControllerProvider.notifier)
                      .updateCaption(value);
                },
                decoration: const InputDecoration(
                  labelText: 'Caption',
                  hintText:
                      'Add useful product details, delivery notes, or stock info.',
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 18),
              FilledButton.icon(
                onPressed: !state.canSubmit || state.isSubmitting
                    ? null
                    : () async {
                        final post = await ref
                            .read(uploadFeedControllerProvider.notifier)
                            .submit();

                        if (post != null && context.mounted) {
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Verified product post created.'),
                            ),
                          );
                        }
                      },
                icon: state.isSubmitting
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.cloud_upload_outlined),
                label: const Text('Publish post'),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _createProduct() async {
    final product =
        await ref.read(uploadFeedControllerProvider.notifier).createProduct(
              title: _titleController.text,
              price: _priceController.text,
              location: _locationController.text,
              category: _categoryController.text,
              description: _descriptionController.text,
            );

    if (product == null || !mounted) {
      return;
    }

    _titleController.clear();
    _priceController.clear();
    _locationController.clear();
    _categoryController.clear();
    _descriptionController.clear();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${product.name} is ready to post.')),
    );
  }
}

class _TrustNotice extends StatelessWidget {
  const _TrustNotice();

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.verified_user,
                color: Theme.of(context).colorScheme.primary),
            const SizedBox(width: 12),
            const Expanded(
              child: Text(
                'Create a product listing first, then publish a photo or short video post from that listing.',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CreateProductPanel extends StatelessWidget {
  const _CreateProductPanel({
    required this.titleController,
    required this.priceController,
    required this.locationController,
    required this.categoryController,
    required this.descriptionController,
    required this.loading,
    required this.onCreate,
  });

  final TextEditingController titleController;
  final TextEditingController priceController;
  final TextEditingController locationController;
  final TextEditingController categoryController;
  final TextEditingController descriptionController;
  final bool loading;
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ExpansionTile(
        leading: const Icon(Icons.add_business_outlined),
        title: const Text('Create product listing'),
        subtitle: const Text('Use real product details for the feed'),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        children: [
          TextField(
            controller: titleController,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
              labelText: 'Product name',
              prefixIcon: Icon(Icons.sell_outlined),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: priceController,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Price',
                    prefixText: 'GHS ',
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: locationController,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Location',
                    prefixIcon: Icon(Icons.place_outlined),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          TextField(
            controller: categoryController,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
              labelText: 'Category',
              prefixIcon: Icon(Icons.category_outlined),
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: descriptionController,
            minLines: 2,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Description',
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerRight,
            child: FilledButton.icon(
              onPressed: loading ? null : onCreate,
              icon: loading
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.add),
              label: const Text('Save listing'),
            ),
          ),
        ],
      ),
    );
  }
}

class _NoProductsNotice extends StatelessWidget {
  const _NoProductsNotice();

  @override
  Widget build(BuildContext context) {
    return const Card(
      child: ListTile(
        leading: Icon(Icons.inventory_2_outlined),
        title: Text('No product listings yet'),
        subtitle: Text('Create a listing above before publishing a feed post.'),
      ),
    );
  }
}

class _SelectedProductSummary extends StatelessWidget {
  const _SelectedProductSummary({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: const Icon(Icons.storefront),
        title: Text(product.name),
        subtitle: Text('${product.seller} | ${product.location}'),
        trailing: Text(
          'GHS ${product.price}',
          style: Theme.of(context).textTheme.titleMedium,
        ),
      ),
    );
  }
}

class _MediaPickerPanel extends StatelessWidget {
  const _MediaPickerPanel({
    required this.mediaName,
    required this.mediaType,
    required this.onPickImage,
    required this.onPickVideo,
  });

  final String? mediaName;
  final FeedMediaType? mediaType;
  final VoidCallback onPickImage;
  final VoidCallback onPickVideo;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Product media',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(
              mediaName == null
                  ? 'Select a short video or product image.'
                  : '${mediaType?.storageValue ?? 'media'}: $mediaName',
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                OutlinedButton.icon(
                  onPressed: onPickImage,
                  icon: const Icon(Icons.image_outlined),
                  label: const Text('Image'),
                ),
                const SizedBox(width: 10),
                FilledButton.tonalIcon(
                  onPressed: onPickVideo,
                  icon: const Icon(Icons.videocam_outlined),
                  label: const Text('Video'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _UploadLoadError extends StatelessWidget {
  const _UploadLoadError({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Text(message, textAlign: TextAlign.center),
      ),
    );
  }
}
