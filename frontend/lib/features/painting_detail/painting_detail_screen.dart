import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/router/routes.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/contact.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/art_image.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/responsive.dart';
import '../../core/widgets/site_scaffold.dart';
import '../../data/models/painting.dart';
import '../../data/services/api_client.dart';
import '../../data/services/services.dart';
import '../../providers/cart_provider.dart';
import '../../providers/gallery_provider.dart';

class PaintingDetailScreen extends StatefulWidget {
  const PaintingDetailScreen({super.key, required this.paintingId, this.initial});

  final String paintingId;
  final Painting? initial;

  @override
  State<PaintingDetailScreen> createState() => _PaintingDetailScreenState();
}

class _PaintingDetailScreenState extends State<PaintingDetailScreen> {
  Painting? _painting;
  String? _error;

  @override
  void initState() {
    super.initState();
    _painting = widget.initial;
    _load();
  }

  /// Always fetch fresh so the Available/Sold badge is current.
  Future<void> _load() async {
    try {
      final fresh = await context.read<PaintingService>().fetchById(widget.paintingId);
      if (!mounted) return;
      setState(() {
        _painting = fresh;
        _error = null;
      });
      context.read<GalleryProvider>().upsert(fresh);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _error = e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final painting = _painting;
    Widget content;
    if (painting == null && _error == null) {
      content = const LoadingView(padding: 120);
    } else if (painting == null) {
      content = MessageView(
        icon: Icons.image_not_supported_outlined,
        title: 'Painting not found',
        message: _error,
        actionLabel: 'Back to gallery',
        onAction: () => goToGallery(context),
      );
    } else {
      content = LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= Breakpoints.tablet;
          final image = _ImagePanel(painting: painting, maxHeight: wide ? 680 : 460);
          final info = _InfoPanel(painting: painting);
          if (wide) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 6, child: image),
                const SizedBox(width: 56),
                Expanded(flex: 5, child: info),
              ],
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [image, const SizedBox(height: 28), info],
          );
        },
      );
    }

    return SiteScaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            ContentWidth(padVertical: 32, child: content),
            const SiteFooter(),
          ],
        ),
      ),
    );
  }
}

class _ImagePanel extends StatelessWidget {
  const _ImagePanel({required this.painting, required this.maxHeight});

  final Painting painting;
  final double maxHeight;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        MouseRegion(
          cursor: SystemMouseCursors.zoomIn,
          child: GestureDetector(
            onTap: () => showZoomableImage(context, painting.imageUrl, title: painting.title),
            child: Container(
              width: double.infinity,
              constraints: BoxConstraints(maxHeight: maxHeight, minHeight: 280),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.linen,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                child: Hero(
                  tag: 'painting-${painting.id}',
                  child: DecoratedBox(
                    decoration: const BoxDecoration(
                      boxShadow: [BoxShadow(color: Color(0x2E000000), blurRadius: 24, offset: Offset(0, 12))],
                    ),
                    child: ArtImage(painting.imageUrl, fit: BoxFit.contain),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.zoom_in, size: 16, color: AppColors.muted),
            const SizedBox(width: 6),
            Text('Click the painting to view in full resolution', style: AppText.label(size: 12)),
          ],
        ),
      ],
    );
  }
}

class _InfoPanel extends StatelessWidget {
  const _InfoPanel({required this.painting});

  final Painting painting;

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final inCart = cart.contains(painting.id);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        StatusChip.forStatus(painting.status.value),
        const SizedBox(height: 16),
        Text(painting.title, style: AppText.headline(size: context.isMobile ? 34 : 44)),
        const SizedBox(height: 12),
        Text(
          painting.isSold ? 'Sold — in a private collection' : formatInr(painting.price),
          style: AppText.headline(size: 28).copyWith(
            color: painting.isSold ? AppColors.muted : AppColors.terracotta,
          ),
        ),
        const SizedBox(height: 24),
        const Divider(),
        _Detail(label: 'Medium', value: painting.category.label),
        _Detail(label: 'Dimensions', value: painting.dimensions),
        if (painting.year != null) _Detail(label: 'Year', value: '${painting.year}'),
        const _Detail(label: 'Edition', value: 'Original, signed (1 of 1)'),
        const Divider(),
        const SizedBox(height: 24),
        if (painting.isSold)
          const SizedBox(
            width: double.infinity,
            child: FilledButton(onPressed: null, child: Text('Sold')),
          )
        else ...[
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () {
                cart.add(painting);
                Navigator.of(context).pushNamed(Routes.checkout);
              },
              child: const Text('Buy now'),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: inCart
                  ? () => Navigator.of(context).pushNamed(Routes.cart)
                  : () {
                      cart.add(painting);
                      showMessage(context, '"${painting.title}" added to your cart');
                    },
              icon: Icon(inCart ? Icons.check : Icons.add_shopping_cart_outlined, size: 18),
              label: Text(inCart ? 'In your cart — view cart' : 'Add to cart'),
            ),
          ),
        ],
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.sage,
                  foregroundColor: Colors.white,
                ),
                onPressed: () => openArtistWhatsApp(context, paintingInquiryMessage(painting)),
                icon: const Icon(Icons.chat_outlined, size: 18),
                label: const Text('Ask Artist on WhatsApp'),
              ),
            ),
            const SizedBox(width: 12),
            Builder(
              builder: (btnContext) => context.isMobile
                  ? IconButton.outlined(
                      tooltip: 'Share',
                      onPressed: () => sharePainting(btnContext, painting),
                      icon: const Icon(Icons.share_outlined, size: 20),
                    )
                  : OutlinedButton.icon(
                      onPressed: () => sharePainting(btnContext, painting),
                      icon: const Icon(Icons.share_outlined, size: 18),
                      label: const Text('Share'),
                    ),
            ),
          ],
        ),
        const SizedBox(height: 32),
        if (painting.description.isNotEmpty) ...[
          Text('THE STORY', style: AppText.overline()),
          const SizedBox(height: 10),
          Text(painting.description, style: AppText.body(size: 16)),
          const SizedBox(height: 32),
        ],
        Panel(
          padding: const EdgeInsets.all(20),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.local_shipping_outlined, color: AppColors.sage),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  'Free shipping across India. Paintings are wrapped with care and '
                  'dispatched within 5–7 days with a certificate of authenticity.',
                  style: AppText.body(size: 14, color: AppColors.muted),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        TextButton.icon(
          onPressed: () => Navigator.of(context).pushNamed(Routes.commission),
          icon: const Icon(Icons.brush_outlined, size: 18),
          label: const Text('Love this style? Commission something similar'),
        ),
      ],
    );
  }
}

class _Detail extends StatelessWidget {
  const _Detail({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          SizedBox(width: 120, child: Text(label, style: AppText.label())),
          Expanded(child: Text(value, style: AppText.body(size: 15))),
        ],
      ),
    );
  }
}
