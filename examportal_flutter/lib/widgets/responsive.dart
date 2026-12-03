import 'package:flutter/material.dart';

/// Replaces the Bootstrap grid breakpoint used by the dashboards (col-md-*).
bool isWide(BuildContext context) => MediaQuery.sizeOf(context).width >= 900;

/// Centers content and limits its width (like `.container`).
class Constrained extends StatelessWidget {
  const Constrained({super.key, required this.child, this.maxWidth = 900});
  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) => Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: child,
        ),
      );
}
