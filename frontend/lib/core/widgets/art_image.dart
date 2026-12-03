import 'package:flutter/material.dart';

import '../config/api_config.dart';
import '../theme/app_theme.dart';

/// Network image for artwork with a calm placeholder while loading / on error.
class ArtImage extends StatelessWidget {
  const ArtImage(this.url, {super.key, this.fit = BoxFit.cover});

  final String? url;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final resolved = ApiConfig.resolveImage(url);
    if (resolved.isEmpty) return const _Placeholder(icon: Icons.image_outlined);
    return Image.network(
      resolved,
      fit: fit,
      filterQuality: FilterQuality.medium,
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return const _Placeholder(loading: true);
      },
      errorBuilder: (context, error, stack) => const _Placeholder(icon: Icons.broken_image_outlined),
    );
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder({this.icon, this.loading = false});

  final IconData? icon;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.linen,
      alignment: Alignment.center,
      constraints: const BoxConstraints(minHeight: 120, minWidth: 120),
      child: loading
          ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2))
          : Icon(icon, color: AppColors.muted, size: 32),
    );
  }
}

/// Full-screen viewer with pinch / scroll zoom (InteractiveViewer).
Future<void> showZoomableImage(BuildContext context, String? url, {String? title}) {
  return Navigator.of(context).push(
    PageRouteBuilder<void>(
      opaque: false,
      barrierColor: Colors.black,
      pageBuilder: (context, animation, secondary) => FadeTransition(
        opacity: animation,
        child: _ZoomViewer(url: url, title: title),
      ),
    ),
  );
}

class _ZoomViewer extends StatefulWidget {
  const _ZoomViewer({required this.url, this.title});
  final String? url;
  final String? title;

  @override
  State<_ZoomViewer> createState() => _ZoomViewerState();
}

class _ZoomViewerState extends State<_ZoomViewer> {
  final _controller = TransformationController();
  TapDownDetails? _lastTap;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _toggleZoom(TapDownDetails details) {
    if (_controller.value.getMaxScaleOnAxis() > 1.01) {
      _controller.value = Matrix4.identity();
    } else {
      const scale = 2.5;
      final p = details.localPosition;
      // Scale around the tapped point.
      _controller.value = Matrix4.identity()
        ..setEntry(0, 0, scale)
        ..setEntry(1, 1, scale)
        ..setEntry(0, 3, -p.dx * (scale - 1))
        ..setEntry(1, 3, -p.dy * (scale - 1));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(
              onDoubleTapDown: (d) => _lastTap = d,
              onDoubleTap: () {
                final tap = _lastTap;
                if (tap != null) _toggleZoom(tap);
              },
              child: InteractiveViewer(
                transformationController: _controller,
                minScale: 1,
                maxScale: 6,
                child: Center(child: ArtImage(widget.url, fit: BoxFit.contain)),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Row(
                children: [
                  IconButton(
                    tooltip: 'Close',
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close, color: Colors.white),
                  ),
                  if (widget.title != null)
                    Expanded(
                      child: Text(
                        widget.title!,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.body(color: Colors.white),
                      ),
                    ),
                ],
              ),
            ),
          ),
          Positioned(
            bottom: 24,
            left: 0,
            right: 0,
            child: Center(
              child: Text(
                'Pinch or scroll to zoom · double-tap to toggle',
                style: AppText.label(size: 12, color: Colors.white70),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
