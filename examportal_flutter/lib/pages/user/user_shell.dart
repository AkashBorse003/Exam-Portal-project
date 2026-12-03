import 'package:flutter/material.dart';

import '../../models/category.dart';
import '../../services/api_client.dart';
import '../../services/locator.dart';
import '../../widgets/dashboard_shell.dart';
import '../../widgets/dialogs.dart';
import '../../widgets/side_menu.dart';

/// Port of UserDashbaordComponent + UserSidebarComponent.
class UserShell extends StatefulWidget {
  const UserShell({super.key, required this.child});
  final Widget child;

  @override
  State<UserShell> createState() => _UserShellState();
}

class _UserShellState extends State<UserShell> {
  List<Category> _categories = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final data = await categoryService.getCategories();
      if (mounted) setState(() => _categories = data);
    } on ApiException {
      if (mounted) showSnack(context, 'Error In loading category from server');
    }
  }

  @override
  Widget build(BuildContext context) {
    return DashboardShell(
      child: widget.child,
      menuBuilder: (onNavigate) => SideMenu(
        header: 'Categories',
        onNavigate: onNavigate,
        entries: [
          const MenuEntry(icon: Icons.quiz, label: 'All Quizzes', route: '/user-dashboard/0'),
          const MenuEntry(icon: Icons.history, label: 'Exam History', route: '/user-dashboard/history'),
          const MenuEntry(icon: Icons.notifications, label: 'Notifications', route: '/user-dashboard/notifications'),
          for (final c in _categories)
            MenuEntry(icon: Icons.quiz, label: c.title, route: '/user-dashboard/${c.cid}'),
        ],
      ),
    );
  }
}
