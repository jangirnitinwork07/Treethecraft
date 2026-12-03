import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/router/routes.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/site_scaffold.dart';
import '../../providers/gallery_provider.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..forward();

  @override
  void initState() {
    super.initState();
    // Start loading the gallery while the splash is showing.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<GalleryProvider>().refresh();
    });
    Future.delayed(const Duration(milliseconds: 1700), () {
      if (mounted) goToGallery(context);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final fade = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    return Scaffold(
      backgroundColor: AppColors.cream,
      body: Center(
        child: FadeTransition(
          opacity: fade,
          child: SlideTransition(
            position: Tween(begin: const Offset(0, 0.08), end: Offset.zero).animate(fade),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Logo(size: 40),
                const SizedBox(height: 12),
                Text('ORIGINAL PAINTINGS · COMMISSIONS', style: AppText.overline(color: AppColors.muted)),
                const SizedBox(height: 32),
                Container(width: 48, height: 2, color: AppColors.terracotta),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
