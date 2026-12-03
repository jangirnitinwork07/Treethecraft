import 'package:flutter/material.dart';

class Breakpoints {
  Breakpoints._();
  static const double mobile = 600;
  static const double tablet = 900;
  static const double desktop = 1200;
  static const double maxContentWidth = 1200;
}

extension ResponsiveContext on BuildContext {
  double get screenWidth => MediaQuery.sizeOf(this).width;
  bool get isMobile => screenWidth < Breakpoints.mobile;
  bool get isWide => screenWidth >= Breakpoints.tablet;
}

/// Horizontal page padding that grows with the screen.
double pagePadding(double width) {
  if (width < Breakpoints.mobile) return 16;
  if (width < Breakpoints.tablet) return 28;
  return 40;
}

/// Centers content and caps it at [maxWidth] — keeps wide web layouts calm.
class ContentWidth extends StatelessWidget {
  const ContentWidth({
    super.key,
    required this.child,
    this.maxWidth = Breakpoints.maxContentWidth,
    this.padVertical = 0,
  });

  final Widget child;
  final double maxWidth;
  final double padVertical;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: pagePadding(constraints.maxWidth),
                vertical: padVertical,
              ),
              child: child,
            ),
          ),
        );
      },
    );
  }
}
