import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../services/locator.dart';

/// Port of <app-navbar>: book icon + "OnlineQuiz" title, Login / Logout on the right.
/// (Angular showed both buttons all the time; here Login shows when signed out and
/// Logout when signed in.)
class NavBar extends StatelessWidget implements PreferredSizeWidget {
  const NavBar({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: authService,
      builder: (context, _) => AppBar(
        title: InkWell(
          onTap: () => context.go('/'),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.menu_book),
              SizedBox(width: 12),
              Text('OnlineQuiz', style: TextStyle(fontFamily: 'Georgia')),
            ],
          ),
        ),
        actions: [
          if (!authService.isLoggedIn)
            TextButton(
              style: TextButton.styleFrom(foregroundColor: Colors.white),
              onPressed: () => context.go('/login'),
              child: const Text('Login'),
            )
          else
            TextButton(
              style: TextButton.styleFrom(foregroundColor: Colors.white),
              onPressed: () async {
                await authService.logout();
                if (context.mounted) context.go('/');
              },
              child: const Text('Logout'),
            ),
          const SizedBox(width: 8),
        ],
      ),
    );
  }
}

/// A page with the navbar on top - used by every screen that is not inside a dashboard shell.
class PageScaffold extends StatelessWidget {
  const PageScaffold({super.key, required this.body, this.background});
  final Widget body;
  final Color? background;

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: background,
        appBar: const NavBar(),
        body: body,
      );
}
