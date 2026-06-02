import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import '../models/feed_media_type.dart';

class FeedMediaView extends StatefulWidget {
  const FeedMediaView({
    super.key,
    required this.mediaUrl,
    required this.mediaType,
    required this.isActive,
    required this.shouldPreload,
  });

  final String mediaUrl;
  final FeedMediaType mediaType;
  final bool isActive;
  final bool shouldPreload;

  @override
  State<FeedMediaView> createState() => _FeedMediaViewState();
}

class _FeedMediaViewState extends State<FeedMediaView> {
  VideoPlayerController? _controller;
  bool _initializing = false;

  @override
  void initState() {
    super.initState();
    _syncVideoLifecycle();
  }

  @override
  void didUpdateWidget(covariant FeedMediaView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.mediaUrl != widget.mediaUrl ||
        oldWidget.shouldPreload != widget.shouldPreload ||
        oldWidget.isActive != widget.isActive) {
      _syncVideoLifecycle();
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.mediaType == FeedMediaType.image) {
      return _ImageMedia(url: widget.mediaUrl);
    }

    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) {
      return const ColoredBox(
        color: Colors.black,
        child: Center(child: CircularProgressIndicator()),
      );
    }

    return ColoredBox(
      color: Colors.black,
      child: FittedBox(
        fit: BoxFit.cover,
        child: SizedBox(
          width: controller.value.size.width,
          height: controller.value.size.height,
          child: VideoPlayer(controller),
        ),
      ),
    );
  }

  Future<void> _syncVideoLifecycle() async {
    if (widget.mediaType != FeedMediaType.video) {
      return;
    }

    if (!widget.shouldPreload) {
      await _controller?.pause();
      return;
    }

    await _initializeController();

    if (!mounted || _controller == null) {
      return;
    }

    if (widget.isActive) {
      await _controller!.play();
    } else {
      await _controller!.pause();
    }
  }

  Future<void> _initializeController() async {
    if (_controller != null ||
        _initializing ||
        !_isNetworkMedia(widget.mediaUrl)) {
      return;
    }

    _initializing = true;
    final controller = VideoPlayerController.networkUrl(
      Uri.parse(widget.mediaUrl),
      videoPlayerOptions: VideoPlayerOptions(mixWithOthers: true),
    );
    _controller = controller;

    await controller.setLooping(true);
    await controller.setVolume(0);
    await controller.initialize();

    if (mounted) {
      setState(() {});
    }
    _initializing = false;
  }

  bool _isNetworkMedia(String url) {
    return url.startsWith('http://') || url.startsWith('https://');
  }
}

class _ImageMedia extends StatelessWidget {
  const _ImageMedia({required this.url});

  final String url;

  @override
  Widget build(BuildContext context) {
    if (!url.startsWith('http://') && !url.startsWith('https://')) {
      return const ColoredBox(
        color: Colors.black,
        child: Center(
          child: Icon(Icons.image, color: Colors.white70, size: 92),
        ),
      );
    }

    return Image.network(
      url,
      fit: BoxFit.cover,
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) {
          return child;
        }

        return const ColoredBox(
          color: Colors.black,
          child: Center(child: CircularProgressIndicator()),
        );
      },
      errorBuilder: (context, error, stackTrace) {
        return const ColoredBox(
          color: Colors.black,
          child: Center(
            child: Icon(Icons.broken_image_outlined, color: Colors.white70),
          ),
        );
      },
    );
  }
}
