import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/widgets/common.dart';
import '../../core/widgets/responsive.dart';
import '../../core/widgets/site_scaffold.dart';
import '../../providers/gallery_provider.dart';
import 'widgets/category_filter_bar.dart';
import 'widgets/gallery_toolbar.dart';
import 'widgets/hero_banner.dart';
import 'widgets/painting_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _collectionKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final gallery = context.read<GalleryProvider>();
      if (!gallery.loading) gallery.refresh();
    });
  }

  void _scrollToCollection() {
    final ctx = _collectionKey.currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(ctx, duration: const Duration(milliseconds: 600), curve: Curves.easeInOut);
    }
  }

  @override
  Widget build(BuildContext context) {
    final gallery = context.watch<GalleryProvider>();
    final paintings = gallery.visible;

    return SiteScaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          // Grid geometry: 2 columns on phones, 3 on tablets, 4 on desktop.
          final columns = width < Breakpoints.mobile
              ? 2
              : width < Breakpoints.desktop
                  ? 3
                  : 4;
          final spacing = width < Breakpoints.mobile ? 14.0 : 28.0;
          final contentWidth = math.min(width, Breakpoints.maxContentWidth);
          final hPad = pagePadding(width) + (width - contentWidth) / 2;
          final innerWidth = width - hPad * 2;
          final tileWidth = (innerWidth - spacing * (columns - 1)) / columns;
          final tileHeight = tileWidth * 1.25 + (width < Breakpoints.mobile ? 78 : 92);

          Widget body;
          if (gallery.loading && !gallery.loadedOnce) {
            body = const SliverToBoxAdapter(child: LoadingView());
          } else if (gallery.error != null && !gallery.loadedOnce) {
            body = SliverToBoxAdapter(child: MessageView.error(gallery.error!, onRetry: gallery.refresh));
          } else if (paintings.isEmpty) {
            body = SliverToBoxAdapter(
              child: MessageView(
                icon: Icons.palette_outlined,
                title: gallery.all.isEmpty ? 'The gallery is being hung' : 'Nothing here yet',
                message: gallery.all.isEmpty
                    ? 'New paintings will appear here soon.'
                    : gallery.query.trim().isNotEmpty
                        ? 'No paintings match "${gallery.query.trim()}"'
                            '${gallery.filter == GalleryFilter.all ? '' : ' in ${gallery.filter.label}'}. '
                            'Try a different search.'
                        : 'No paintings match "${gallery.filter.label}". Try another filter.',
              ),
            );
          } else {
            body = SliverPadding(
              padding: EdgeInsets.symmetric(horizontal: hPad),
              sliver: SliverGrid(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: columns,
                  mainAxisSpacing: spacing + 8,
                  crossAxisSpacing: spacing,
                  mainAxisExtent: tileHeight,
                ),
                delegate: SliverChildBuilderDelegate(
                  (context, i) => PaintingCard(painting: paintings[i]),
                  childCount: paintings.length,
                ),
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: gallery.refresh,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(
                  child: HeroBanner(
                    featured: gallery.featured,
                    onExplore: _scrollToCollection,
                  ),
                ),
                SliverToBoxAdapter(
                  key: _collectionKey,
                  child: ContentWidth(
                    padVertical: 0,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 56, bottom: 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SectionTitle(
                            overline: 'The collection',
                            title: 'Paintings',
                            subtitle: 'Every piece is an original — once it finds a home, it is gone.',
                          ),
                          const SizedBox(height: 24),
                          GalleryToolbar(
                            query: gallery.query,
                            sort: gallery.sort,
                            onQueryChanged: gallery.setQuery,
                            onSortChanged: gallery.setSort,
                          ),
                          const SizedBox(height: 16),
                          CategoryFilterBar(
                            selected: gallery.filter,
                            onSelected: gallery.setFilter,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                body,
                const SliverToBoxAdapter(child: SiteFooter()),
              ],
            ),
          );
        },
      ),
    );
  }
}
