import 'package:flutter/material.dart';

import 'nav_bar.dart';
import 'responsive.dart';

/// Replaces the Bootstrap "col-md-3 sidebar + col-md-9 content" dashboards.
/// Wide screens: permanent sidebar on the left.
/// Narrow screens (phones): the sidebar moves into a Drawer.
class DashboardShell extends StatelessWidget {
  const DashboardShell({
    super.key,
    required this.menuBuilder,
    required this.child,
    this.menuWidth = 260,
  });

  /// Builds the sidebar. `onNavigate` closes the drawer on small screens.
  final Widget Function(VoidCallback? onNavigate) menuBuilder;
  final Widget child;
  final double menuWidth;

  @override
  Widget build(BuildContext context) {
    if (isWide(context)) {
      return Scaffold(
        appBar: const NavBar(),
        body: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: menuWidth,
              child: SingleChildScrollView(child: menuBuilder(null)),
            ),
            Expanded(child: child),
          ],
        ),
      );
    }
    return Scaffold(
      appBar: const NavBar(),
      drawer: Drawer(
        child: SafeArea(
          child: Builder(
            builder: (ctx) => SingleChildScrollView(
              child: menuBuilder(() => Navigator.of(ctx).pop()),
            ),
          ),
        ),
      ),
      body: child,
    );
  }
}
