import 'package:flutter/material.dart';

import 'router.dart';
import 'widgets/loading_overlay.dart';

/// Angular Material "indigo-pink" look: indigo primary, pink accent / toolbar.
class ExamPortalApp extends StatelessWidget {
  const ExamPortalApp({super.key});

  @override
  Widget build(BuildContext context) {
    const indigo = Color(0xFF3F51B5);
    const pink = Color(0xFFFF4081);

    return MaterialApp.router(
      title: 'Examportal',
      debugShowCheckedModeBanner: false,
      routerConfig: appRouter,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: indigo, primary: indigo, secondary: pink),
        appBarTheme: const AppBarTheme(
          backgroundColor: pink,
          foregroundColor: Colors.white,
          iconTheme: IconThemeData(color: Colors.white),
        ),
        scaffoldBackgroundColor: const Color(0xFFFAFAFA),
      ),
      // global "Please Wait.." overlay (ngx-ui-loader)
      builder: (context, child) => LoadingOverlay(child: child ?? const SizedBox.shrink()),
    );
  }
}
