import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class MenuEntry {
  final IconData icon;
  final String label;
  final String? route;
  final VoidCallback? onTap;
  const MenuEntry({required this.icon, required this.label, this.route, this.onTap});
}

/// Shared sidebar list used by both the admin and the user dashboards
/// (Angular's <app-sidebar> and <app-user-sidebar>).
class SideMenu extends StatelessWidget {
  const SideMenu({super.key, required this.header, required this.entries, this.onNavigate});
  final String header;
  final List<MenuEntry> entries;

  /// Called after an entry is tapped (used to close the Drawer on small screens).
  final VoidCallback? onNavigate;

  @override
  Widget build(BuildContext context) {
    final current = GoRouterState.of(context).uri.path;
    return Card(
      margin: const EdgeInsets.all(8),
      child: ListView(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Text(header, style: const TextStyle(fontWeight: FontWeight.bold)),
          ),
          for (final e in entries)
            ListTile(
              leading: Icon(e.icon),
              title: Text(e.label),
              selected: e.route != null && e.route == current,
              onTap: () {
                onNavigate?.call();
                if (e.onTap != null) {
                  e.onTap!();
                } else if (e.route != null) {
                  context.go(e.route!);
                }
              },
            ),
        ],
      ),
    );
  }
}
