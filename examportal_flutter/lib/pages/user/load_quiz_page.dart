import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../models/quiz.dart';
import '../../services/api_client.dart';
import '../../services/locator.dart';
import '../../widgets/dialogs.dart';

/// cid == 0 -> all active quizzes, otherwise active quizzes of that category.
class LoadQuizPage extends StatefulWidget {
  const LoadQuizPage({super.key, required this.cid});
  final int cid;

  @override
  State<LoadQuizPage> createState() => _LoadQuizPageState();
}

class _LoadQuizPageState extends State<LoadQuizPage> {
  List<Quiz>? _quizzes; // null while loading

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final data = widget.cid == 0
          ? await quizService.getActiveQuizzes()
          : await quizService.getActiveQuizzesOfCategory(widget.cid);
      if (mounted) setState(() => _quizzes = data);
    } on ApiException {
      if (mounted) {
        setState(() => _quizzes = []);
        showSnack(context, 'Error in loading quizzes!!');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final quizzes = _quizzes;
    return Column(
      children: [
        const SizedBox(height: 16),
        const Text(
          '-- All Quizzes --',
          style: TextStyle(color: Colors.green, fontSize: 28, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        Expanded(
          child: quizzes == null
              ? const SizedBox.shrink()
              : quizzes.isEmpty
                  ? const Center(
                      child: Text('NO DATA IN THESE CATEGORY !!',
                          style: TextStyle(fontSize: 28), textAlign: TextAlign.center),
                    )
                  : GridView.builder(
                      padding: const EdgeInsets.all(12),
                      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                        maxCrossAxisExtent: 420,
                        mainAxisExtent: 230,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                      ),
                      itemCount: quizzes.length,
                      itemBuilder: (context, i) => _QuizCard(quiz: quizzes[i]),
                    ),
        ),
      ],
    );
  }
}

class _QuizCard extends StatelessWidget {
  const _QuizCard({required this.quiz});
  final Quiz quiz;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const CircleAvatar(child: Icon(Icons.quiz)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(quiz.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleMedium),
                      Text(quiz.category?.title ?? '',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Expanded(
              child: Text(quiz.description, maxLines: 3, overflow: TextOverflow.ellipsis),
            ),
            Wrap(
              spacing: 4,
              children: [
                TextButton(
                  onPressed: () => showSnack(context, quiz.description),
                  child: const Text('VIEW'),
                ),
                TextButton(
                  style: TextButton.styleFrom(foregroundColor: const Color(0xFFFF4081)),
                  onPressed: () => context.go('/user-dashboard/instruction/${quiz.qid}'),
                  child: const Text('START'),
                ),
                TextButton(onPressed: null, child: Text('QUES-${quiz.numberOfQuetions}')),
                TextButton(onPressed: null, child: Text('M.M-${quiz.maxMarks}')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
