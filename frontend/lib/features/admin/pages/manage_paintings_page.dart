import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/art_image.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/responsive.dart';
import '../../../data/models/painting.dart';
import '../../../data/services/api_client.dart';
import '../../../providers/admin_provider.dart';
import '../../../providers/gallery_provider.dart';
import '../painting_form_screen.dart';

class ManagePaintingsPage extends StatefulWidget {
  const ManagePaintingsPage({super.key});

  @override
  State<ManagePaintingsPage> createState() => _ManagePaintingsPageState();
}

class _ManagePaintingsPageState extends State<ManagePaintingsPage> {
  String _query = '';
  PaintingStatus? _status;

  Future<void> _openForm([Painting? painting]) async {
    // The form saves through AdminProvider and refreshes the public gallery itself.
    await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => PaintingFormScreen(painting: painting)),
    );
  }

  Future<void> _toggleStatus(Painting p) async {
    final next = p.isSold ? PaintingStatus.available : PaintingStatus.sold;
    try {
      await context.read<AdminProvider>().setPaintingStatus(p, next);
      if (!mounted) return;
      context.read<GalleryProvider>().refresh();
      showMessage(context, '"${p.title}" marked ${next.label.toLowerCase()}');
    } on ApiException catch (e) {
      if (mounted) showMessage(context, e.message, error: true);
    }
  }

  Future<void> _delete(Painting p) async {
    final ok = await confirmDialog(
      context,
      title: 'Delete painting?',
      message: '"${p.title}" will be removed from the gallery. Past orders keep their record.',
      confirmLabel: 'Delete',
      destructive: true,
    );
    if (!ok || !mounted) return;
    try {
      await context.read<AdminProvider>().deletePainting(p.id);
      if (!mounted) return;
      context.read<GalleryProvider>().refresh();
      showMessage(context, 'Painting deleted');
    } on ApiException catch (e) {
      if (mounted) showMessage(context, e.message, error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final admin = context.watch<AdminProvider>();
    final q = _query.toLowerCase();
    final paintings = admin.paintings
        .where((p) => _status == null || p.status == _status)
        .where((p) => q.isEmpty || p.title.toLowerCase().contains(q))
        .toList();
    final pad = pagePadding(context.screenWidth);

    return Scaffold(
      backgroundColor: AppColors.cream,
      floatingActionButton: context.isMobile
          ? FloatingActionButton(
              onPressed: () => _openForm(),
              backgroundColor: AppColors.charcoal,
              foregroundColor: AppColors.cream,
              tooltip: 'Add painting',
              child: const Icon(Icons.add),
            )
          : null,
      body: RefreshIndicator(
        onRefresh: admin.loadPaintings,
        child: ListView(
          padding: EdgeInsets.fromLTRB(pad, pad, pad, 96),
          children: [
            Row(
              children: [
                const Expanded(child: SectionTitle(overline: 'Inventory', title: 'Paintings')),
                if (!context.isMobile)
                  FilledButton.icon(
                    onPressed: () => _openForm(),
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('Add painting'),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                SizedBox(
                  width: context.isMobile ? double.infinity : 280,
                  child: TextField(
                    onChanged: (v) => setState(() => _query = v),
                    decoration: const InputDecoration(
                      hintText: 'Search by title',
                      prefixIcon: Icon(Icons.search),
                      isDense: true,
                    ),
                  ),
                ),
                for (final s in <PaintingStatus?>[null, ...PaintingStatus.values])
                  ChoiceChip(
                    label: Text(s?.label ?? 'All'),
                    selected: _status == s,
                    onSelected: (_) => setState(() => _status = s),
                    labelStyle: AppText.label(color: _status == s ? AppColors.cream : AppColors.charcoal),
                    selectedColor: AppColors.charcoal,
                  ),
              ],
            ),
            const SizedBox(height: 20),
            if (admin.loadingPaintings && admin.paintings.isEmpty)
              const LoadingView()
            else if (admin.error != null && admin.paintings.isEmpty)
              MessageView.error(admin.error!, onRetry: admin.loadPaintings)
            else if (paintings.isEmpty)
              MessageView(
                icon: Icons.palette_outlined,
                title: admin.paintings.isEmpty ? 'No paintings yet' : 'No matches',
                message: admin.paintings.isEmpty ? 'Upload your first painting to open the gallery.' : null,
                actionLabel: admin.paintings.isEmpty ? 'Add painting' : null,
                onAction: admin.paintings.isEmpty ? () => _openForm() : null,
              )
            else
              for (final p in paintings)
                _AdminPaintingTile(
                  painting: p,
                  onEdit: () => _openForm(p),
                  onToggle: () => _toggleStatus(p),
                  onDelete: () => _delete(p),
                ),
          ],
        ),
      ),
    );
  }
}

class _AdminPaintingTile extends StatelessWidget {
  const _AdminPaintingTile({
    required this.painting,
    required this.onEdit,
    required this.onToggle,
    required this.onDelete,
  });

  final Painting painting;
  final VoidCallback onEdit;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final mobile = context.isMobile;
    final p = painting;

    final actions = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(p.isSold ? 'Sold' : 'Available', style: AppText.label(size: 12)),
        Switch(
          value: p.isAvailable,
          activeTrackColor: AppColors.sage,
          onChanged: (_) => onToggle(),
        ),
        IconButton(tooltip: 'Edit', onPressed: onEdit, icon: const Icon(Icons.edit_outlined)),
        IconButton(
          tooltip: 'Delete',
          onPressed: onDelete,
          icon: const Icon(Icons.delete_outline, color: AppColors.error),
        ),
      ],
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Panel(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Row(
              children: [
                InkWell(
                  onTap: () => showZoomableImage(context, p.imageUrl, title: p.title),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: SizedBox(width: 72, height: 86, child: ArtImage(p.imageUrl)),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(p.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.headline(size: 20)),
                      const SizedBox(height: 2),
                      Text(
                        '${p.category.label} · ${p.dimensions}${p.year != null ? ' · ${p.year}' : ''}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.label(size: 12.5),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Text(
                            formatInr(p.price),
                            style: AppText.label(size: 14, color: AppColors.charcoal).copyWith(fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(width: 10),
                          StatusChip.forStatus(p.status.value),
                        ],
                      ),
                    ],
                  ),
                ),
                if (!mobile) actions,
              ],
            ),
            if (mobile) Align(alignment: Alignment.centerRight, child: actions),
          ],
        ),
      ),
    );
  }
}
