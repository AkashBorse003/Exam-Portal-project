import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../widgets/nav_bar.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return PageScaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 700),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text("Let's Quiz", style: t.displaySmall?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 32),
                Text('Test Your Skill And Become a Master',
                    textAlign: TextAlign.center, style: t.headlineSmall),
                const SizedBox(height: 12),
                Text('We Organize Quizzes On Various Topics.',
                    textAlign: TextAlign.center, style: t.titleMedium),
                const SizedBox(height: 12),
                const Text(
                  "Sign Up if you haven't already and get access to millions of quizzes on the topic of your interest.",
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                Text('Start Your Journey Here:',
                    style: t.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () => context.go('/signup'),
                  child: const Text('SignUp'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
