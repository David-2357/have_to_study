import 'package:flutter/material.dart';

/// Constrains page content to a readable max width on tablets, landscape, and desktop
/// while leaving compact phone viewports untouched.
class ResponsiveContent extends StatelessWidget {
  final Widget child;
  final double maxWidth;

  const ResponsiveContent({
    super.key,
    required this.child,
    this.maxWidth = 760,
  });

  static bool isWide(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= 640;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width <= maxWidth) return child;

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}
