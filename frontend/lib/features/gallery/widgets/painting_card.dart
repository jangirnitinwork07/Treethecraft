import 'package:flutter/material.dart';

import '../../../core/router/routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/art_image.dart';
import '../../../core/widgets/common.dart';
import '../../../data/models/painting.dart';

class PaintingCard extends StatefulWidget {
  const PaintingCard({super.key, required this.painting});

  final Painting painting;

  @override
  State<PaintingCard> createState() => _PaintingCardState();
}

class _PaintingCardState extends State<PaintingCard> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final p = widget.painting;
    final compact = MediaQuery.sizeOf(context).width < 600;

    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: () => Navigator.of(context).pushNamed(Routes.painting(p.id), arguments: p),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Expanded (not a fixed ratio) so larger text sizes can never overflow the tile.
            Expanded(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOut,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: AppColors.linen,
                  borderRadius: BorderRadius.circular(6),
                  boxShadow: [
                    BoxShadow(
                      color: _hover ? const Color(0x33000000) : const Color(0x14000000),
                      blurRadius: _hover ? 28 : 12,
                      offset: Offset(0, _hover ? 14 : 6),
                    ),
                  ],
                ),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Hero(
                      tag: 'painting-${p.id}',
                      child: AnimatedScale(
                        scale: _hover ? 1.03 : 1,
                        duration: const Duration(milliseconds: 350),
                        child: ArtImage(p.imageUrl),
                      ),
                    ),
                    if (p.isSold)
                      Container(color: const Color(0x40FAF8F5)),
                    Positioned(
                      top: 10,
                      left: 10,
                      child: StatusChip.forStatus(p.status.value),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: compact ? 10 : 14),
            Text(
              p.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppText.headline(size: compact ? 18 : 22),
            ),
            const SizedBox(height: 2),
            Text(
              '${p.category.label} · ${p.dimensions}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppText.label(size: compact ? 11.5 : 13),
            ),
            const SizedBox(height: 4),
            Text(
              p.isSold ? 'Sold' : formatInr(p.price),
              style: AppText.label(
                size: compact ? 13.5 : 15,
                color: p.isSold ? AppColors.muted : AppColors.terracotta,
              ).copyWith(fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}
