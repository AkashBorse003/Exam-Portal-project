import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../services/locator.dart';
import '../../widgets/dashboard_shell.dart';
import '../../widgets/side_menu.dart';

/// Port of admin DashboardComponent + SidebarComponent.
class AdminShell extends StatelessWidget {
  const AdminShell({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DashboardShell(
      child: child,
      menuBuilder: (onNavigate) => SideMenu(
        header: 'Menu',
        onNavigate: onNavigate,
        entries: [
          const MenuEntry(icon: Icons.home, label: 'Home', route: '/admin'),
          const MenuEntry(icon: Icons.account_circle, label: 'Profile', route: '/admin/profile'),
          const MenuEntry(icon: Icons.list, label: 'Categories', route: '/admin/categories'),
          const MenuEntry(
              icon: Icons.add_circle_outline, label: 'Add Categories', route: '/admin/add-categories'),
          const MenuEntry(icon: Icons.quiz, label: 'Quizzes', route: '/admin/view-quizes'),
          const MenuEntry(icon: Icons.add, label: 'Add Quiz', route: '/admin/add-quiz'),
          const MenuEntry(icon: Icons.rate_review, label: 'Manual Grading', route: '/admin/manual-grading'),
          const MenuEntry(icon: Icons.visibility, label: 'Proctoring Activity', route: '/admin/proctoring-events'),
          const MenuEntry(icon: Icons.people, label: 'User Management', route: '/admin/users'),
          const MenuEntry(icon: Icons.assignment, label: 'Exam Attempts', route: '/admin/exam-attempts'),
          const MenuEntry(icon: Icons.analytics, label: 'Reports & Rankings', route: '/admin/reports'),
          const MenuEntry(icon: Icons.campaign, label: 'Send Notifications', route: '/admin/notifications'),
          MenuEntry(
            icon: Icons.logout,
            label: 'Logout',
            onTap: () async {
              await authService.logout();
              if (context.mounted) context.go('/login');
            },
          ),
        ],
      ),
    );
  }
}
