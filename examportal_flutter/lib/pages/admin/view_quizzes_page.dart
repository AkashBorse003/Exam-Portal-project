import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../models/quiz.dart';
import '../../services/api_client.dart';
import '../../services/locator.dart';
import '../../widgets/dialogs.dart';

class ViewQuizzesPage extends StatefulWidget {
  const ViewQuizzesPage({super.key});

  @override
  State<ViewQuizzesPage> createState() => _ViewQuizzesPageState();
}

class _ViewQuizzesPageState extends State<ViewQuizzesPage> {
  List<Quiz> _quizzes = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final data = await quizService.quizzes();
      if (mounted) setState(() => _quizzes = data);
    } on ApiException {
      if (mounted) {
        showAlert(context, title: 'Error!!', message: 'Error In Loading Data', kind: AlertKind.error);
      }
    }
  }

  Future<void> _delete(Quiz q) async {
    final ok = await showConfirm(context, title: 'Are You Sure ?', confirmText: 'Delete');
    if (!ok) return;
    try {
      await quizService.deleteQuiz(q.qid!);
      if (!mounted) return;
      setState(() => _quizzes.removeWhere((x) => x.qid == q.qid));
      showAlert(context, title: 'success', message: 'Quiz Deleted Successfully!!', kind: AlertKind.success);
    } on ApiException {
      if (mounted) {
        showAlert(context, title: 'error', message: 'Error In Deleted Quiz!!', kind: AlertKind.error);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    const pink = Color(0xFFFF4081);
    final btn = FilledButton.styleFrom(backgroundColor: pink);

    return ListView(
      padding: const EdgeInsets.all(8),
      children: [
        for (final q in _quizzes)
          Card(
            margin: const EdgeInsets.only(top: 15),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(q.title, style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 8),
                  Text(q.description),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 12,
                    runSpacing: 8,
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      FilledButton(
                        style: btn,
                        onPressed: () => context.go(
                            '/admin/view-question/${q.qid}/${Uri.encodeComponent(q.title)}'),
                        child: const Text('Question'),
                      ),
                      Chip(label: Text('MaxMarks ${q.maxMarks}')),
                      Chip(label: Text('NumberOfQuestion ${q.numberOfQuetions}')),
                      FilledButton(
                        style: btn,
                        onPressed: () => context.go('/admin/quiz/${q.qid}'),
                        child: const Text('Update'),
                      ),
                      FilledButton(
                        style: btn,
                        onPressed: () => showSnack(context, 'Quiz attempts is not implemented yet'),
                        child: const Text('Quiz Attempts'),
                      ),
                      IconButton.filled(
                        style: IconButton.styleFrom(backgroundColor: pink),
                        onPressed: () => _delete(q),
                        icon: const Icon(Icons.delete),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        const SizedBox(height: 20),
        Center(
          child: FilledButton(
            style: btn,
            onPressed: () => context.go('/admin/add-quiz'),
            child: const Text('Add New Quiz'),
          ),
        ),
        const SizedBox(height: 20),
      ],
    );
  }
}
