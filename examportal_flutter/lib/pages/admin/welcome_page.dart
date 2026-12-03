import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../services/locator.dart';
import '../../widgets/dialogs.dart';

class WelcomePage extends StatefulWidget {
  const WelcomePage({super.key});
  @override
  State<WelcomePage> createState() => _WelcomePageState();
}

class _WelcomePageState extends State<WelcomePage> {
  late Future<Map<String, dynamic>> _overview;

  @override
  void initState() {
    super.initState();
    _overview = analyticsService.getAdminOverview();
  }

  Widget _metric(String label, dynamic value, IconData icon) => SizedBox(
        width: 190,
        child: Card(child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(icon, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 10),
            Text('$value', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
            Text(label),
          ]),
        )),
      );

  Widget _card(BuildContext context, {required String title, required String text, required String link, required VoidCallback onTap}) {
    return SizedBox(width: 320, child: Card(margin: const EdgeInsets.all(10), child: Padding(
      padding: const EdgeInsets.all(20), child: Column(children: [
        Text(title, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 12), Text(text, textAlign: TextAlign.center),
        const SizedBox(height: 12), TextButton(onPressed: onTap, child: Text(link)),
      ]),
    )));
  }

  @override
  Widget build(BuildContext context) => Container(
        color: const Color(0xFFF4F4F4), width: double.infinity, height: double.infinity,
        child: SingleChildScrollView(padding: const EdgeInsets.all(20), child: Column(children: [
          Text('Welcome To Admin Dashboard', style: Theme.of(context).textTheme.headlineSmall, textAlign: TextAlign.center),
          const SizedBox(height: 20),
          FutureBuilder<Map<String, dynamic>>(
            future: _overview,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) return const Padding(padding: EdgeInsets.all(20), child: CircularProgressIndicator());
              if (snapshot.hasError) return Row(mainAxisAlignment: MainAxisAlignment.center, children: [const Text('Analytics unavailable'), IconButton(onPressed: () => setState(() => _overview = analyticsService.getAdminOverview()), icon: const Icon(Icons.refresh))]);
              final d = snapshot.data ?? {};
              return Wrap(alignment: WrapAlignment.center, children: [
                _metric('Students', d['totalStudents'] ?? 0, Icons.people),
                _metric('Total quizzes', d['totalQuizzes'] ?? 0, Icons.quiz),
                _metric('Active quizzes', d['activeQuizzes'] ?? 0, Icons.play_circle),
                _metric('Submissions', d['totalSubmissions'] ?? 0, Icons.assignment_turned_in),
                _metric('Passed', d['passedSubmissions'] ?? 0, Icons.check_circle),
                _metric('Failed', d['failedSubmissions'] ?? 0, Icons.cancel),
                _metric('Average %', (d['averagePercentage'] as num?)?.toStringAsFixed(1) ?? '0.0', Icons.analytics),
              ]);
            },
          ),
          const SizedBox(height: 20),
          Wrap(alignment: WrapAlignment.center, children: [
            _card(context, title: 'Quiz Management', text: 'Create and manage exams, question banks, scheduling, scoring and publishing settings.', link: 'Go to Quiz Management', onTap: () => context.go('/admin/view-quizes')),
            _card(context, title: 'Question Bank', text: 'Create questions with type, difficulty, marks, tags and explanations.', link: 'Go to Questions', onTap: () => context.go('/admin/view-quizes')),
            _card(context, title: 'User Management', text: 'Manage system users and user groups.', link: 'Go to User Management', onTap: () => showSnack(context, 'Dedicated user-management screens are still pending')),
          ]),
        ])),
      );
}
