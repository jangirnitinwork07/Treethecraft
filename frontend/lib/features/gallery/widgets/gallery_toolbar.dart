import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/responsive.dart';
import '../../../providers/gallery_provider.dart';

/// Search field + sort dropdown shown above the gallery grid.
class GalleryToolbar extends StatefulWidget {
  const GalleryToolbar({
    super.key,
    required this.query,
    required this.sort,
    required this.onQueryChanged,
    required this.onSortChanged,
  });

  final String query;
  final GallerySort sort;
  final ValueChanged<String> onQueryChanged;
  final ValueChanged<GallerySort> onSortChanged;

  @override
  State<GalleryToolbar> createState() => _GalleryToolbarState();
}

class _GalleryToolbarState extends State<GalleryToolbar> {
  late final TextEditingController _controller = TextEditingController(text: widget.query);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _clear() {
    _controller.clear();
    widget.onQueryChanged('');
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final search = TextField(
      controller: _controller,
      onChanged: (v) {
        widget.onQueryChanged(v);
        setState(() {}); // toggle the clear button
      },
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: 'Search paintings by title or story',
        prefixIcon: const Icon(Icons.search, color: AppColors.muted),
        suffixIcon: _controller.text.isEmpty
            ? null
            : IconButton(
                tooltip: 'Clear search',
                icon: const Icon(Icons.close, size: 18),
                onPressed: _clear,
              ),
        isDense: true,
      ),
    );

    final sort = Container(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: AppColors.paper,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<GallerySort>(
          value: widget.sort,
          isExpanded: context.isMobile,
          icon: const Icon(Icons.expand_more, color: AppColors.muted),
          style: AppText.body(size: 14),
          borderRadius: BorderRadius.circular(10),
          dropdownColor: AppColors.paper,
          onChanged: (v) {
            if (v != null) widget.onSortChanged(v);
          },
          items: [
            for (final s in GallerySort.values)
              DropdownMenuItem(
                value: s,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.sort, size: 16, color: AppColors.muted),
                    const SizedBox(width: 8),
                    Text(s.label),
                  ],
                ),
              ),
          ],
        ),
      ),
    );

    if (context.isMobile) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [search, const SizedBox(height: 10), sort],
      );
    }
    return Row(
      children: [
        Expanded(child: search),
        const SizedBox(width: 12),
        sort,
      ],
    );
  }
}
