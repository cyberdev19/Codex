import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/product.dart';
import '../../../core/widgets/app_error_banner.dart';
import '../controllers/upload_feed_controller.dart';
import '../models/feed_media_type.dart';

class UploadFeedPostScreen extends ConsumerWidget {
  const UploadFeedPostScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
              if (state.errorMessage != null) ...[
                AppErrorBanner(message: state.errorMessage!),
                const SizedBox(height: 14),
              ],
              DropdownButtonFormField<Product>(
                initialValue: state.selectedProduct,
                items: state.products.map((product) {
                  return DropdownMenuItem<Product>(
                    value: product,
                    child: Text(product.name),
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
                  labelText: 'Existing product listing',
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
                'Only verified sellers can post. Every feed post must be linked to an existing product listing before media is uploaded.',
              ),
            ),
          ],
        ),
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
