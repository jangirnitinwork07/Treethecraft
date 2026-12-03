import 'package:flutter/material.dart';

import '../../../core/router/routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/art_image.dart';
import '../../../core/widgets/responsive.dart';
import '../../../data/models/painting.dart';

class HeroBanner extends StatelessWidget {
  const HeroBanner({super.key, required this.featured, required this.onExplore});

  final Painting? featured;
  final VoidCallback onExplore;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.cream, Color(0xFFF3EDE4)],
        ),
      ),
      child: ContentWidth(
        padVertical: 0,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= Breakpoints.tablet - 80;
            final text = _Intro(onExplore: onExplore, wide: wide);
            final art = _FramedArt(featured: featured);

            if (wide) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 72),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(flex: 6, child: text),
                    const SizedBox(width: 56),
                    Expanded(flex: 5, child: SizedBox(height: 460, child: art)),
                  ],
                ),
              );
            }
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 36),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 300, child: art),
                  const SizedBox(height: 32),
                  text,
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _Intro extends StatelessWidget {
  const _Intro({required this.onExplore, required this.wide});

  final VoidCallback onExplore;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('ORIGINAL PAINTINGS · MADE BY HAND', style: AppText.overline()),
        const SizedBox(height: 18),
        Text('Art that grows\nslowly, like a tree.', style: AppText.display(context)),
        const SizedBox(height: 20),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Text(
            'Hi, I\'m the hands behind TreeTheCraft. I paint quiet landscapes, '
            'botanicals and everyday light in oil, acrylic and watercolor — '
            'each one a single original, signed and shipped from my studio in India. '
            'Want something made just for you? I take a few commissions every season.',
            style: AppText.body(size: wide ? 16.5 : 15, color: AppColors.muted),
          ),
        ),
        const SizedBox(height: 32),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            FilledButton.icon(
              onPressed: onExplore,
              icon: const Icon(Icons.south, size: 18),
              label: const Text('Explore the gallery'),
            ),
            OutlinedButton(
              onPressed: () => navigateTo(context, Routes.commission),
              child: const Text('Commission a painting'),
            ),
          ],
        ),
      ],
    );
  }
}

/// The newest available painting in a "gallery wall" frame, or an abstract
/// composition when the gallery is still empty.
class _FramedArt extends StatelessWidget {
  const _FramedArt({required this.featured});

  final Painting? featured;

  @override
  Widget build(BuildContext context) {
    final painting = featured;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          right: 0,
          top: 0,
          bottom: 28,
          left: 28,
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.sageSoft,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ),
        Positioned(
          left: 0,
          bottom: 0,
          right: 28,
          top: 28,
          child: GestureDetector(
            onTap: painting == null
                ? null
                : () => Navigator.of(context).pushNamed(Routes.painting(painting.id), arguments: painting),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.paper,
                borderRadius: BorderRadius.circular(2),
                boxShadow: const [
                  BoxShadow(color: Color(0x26000000), blurRadius: 30, offset: Offset(0, 16)),
                ],
              ),
              child: ClipRect(
                child: painting == null ? const _AbstractComposition() : ArtImage(painting.imageUrl),
              ),
            ),
          ),
        ),
        if (painting != null)
          Positioned(
            left: 16,
            bottom: 16,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              color: AppColors.cream,
              child: Text('Newest · ${painting.title}', style: AppText.label(color: AppColors.charcoal)),
            ),
          ),
      ],
    );
  }
}

class _AbstractComposition extends StatelessWidget {
  const _AbstractComposition();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFF4E9DC),
      child: Stack(
        children: [
          Positioned.fill(
            child: Align(
              alignment: const Alignment(0.5, -0.45),
              child: Container(
                width: 90,
                height: 90,
                decoration: const BoxDecoration(color: AppColors.terracotta, shape: BoxShape.circle),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 140,
            child: Container(color: AppColors.sage),
          ),
          Positioned(
            left: -40,
            right: 80,
            bottom: 90,
            height: 90,
            child: Container(
              decoration: const BoxDecoration(
                color: Color(0xFF5F7356),
                borderRadius: BorderRadius.only(topRight: Radius.circular(200)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
