import 'package:flutter/material.dart';

class ContentWidth extends StatelessWidget {
  const ContentWidth({
    super.key,
    required this.child,
    this.maxWidth = 1120,
    this.padVertical = 0,
    this.padHorizontal = 24,
  });

  final Widget child;
  final double maxWidth;
  final double padVertical;
  final double padHorizontal;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Padding(
          padding: EdgeInsets.symmetric(
            vertical: padVertical,
            horizontal: padHorizontal,
          ),
          child: child,
        ),
      ),
    );
  }
}
