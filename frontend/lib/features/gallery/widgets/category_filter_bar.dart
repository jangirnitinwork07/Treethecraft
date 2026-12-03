import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../providers/gallery_provider.dart';

class CategoryFilterBar extends StatelessWidget {
  const CategoryFilterBar({super.key, required this.selected, required this.onSelected});

  final GalleryFilter selected;
  final ValueChanged<GalleryFilter> onSelected;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final filter in GalleryFilter.values) ...[
            ChoiceChip(
              label: Text(filter.label),
              selected: filter == selected,
              onSelected: (_) => onSelected(filter),
              labelStyle: AppText.label(
                color: filter == selected ? AppColors.cream : AppColors.charcoal,
              ),
              selectedColor: AppColors.charcoal,
              backgroundColor: AppColors.paper,
              side: BorderSide(color: filter == selected ? AppColors.charcoal : AppColors.border),
            ),
            if (filter == GalleryFilter.mixedMedia)
              Container(
                width: 1,
                height: 24,
                margin: const EdgeInsets.symmetric(horizontal: 12),
                color: AppColors.border,
              )
            else
              const SizedBox(width: 8),
          ],
        ],
      ),
    );
  }
}
