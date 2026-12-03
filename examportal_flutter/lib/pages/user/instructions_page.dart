import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../constants.dart';
import '../../models/quiz.dart';
import '../../services/api_client.dart';
import '../../services/locator.dart';
import '../../widgets/dialogs.dart';
import '../../widgets/responsive.dart';

class InstructionsPage extends StatefulWidget {
  const InstructionsPage({super.key, required this.qid});
  final int qid;

  @override
  State<InstructionsPage> createState() => _InstructionsPageState();
}

class _InstructionsPageState extends State<InstructionsPage> {
  Quiz? _quiz;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final q = await quizService.getSingleQuiz(widget.qid);
      if (mounted) setState(() => _quiz = q);
    } on ApiException {
      if (mounted) showSnack(context, 'Error in loading quiz data');
    }
  }

  Future<void> _start() async {
    final ok = await showConfirm(context, title: 'Do you want to start the quiz?', confirmText: 'Start');
    if (ok && mounted) context.go('/start/${widget.qid}');
  }

  Widget _bullets(List<Widget> items) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final w in items)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [const Text('•  '), Expanded(child: w)],
              ),
            ),
        ],
      );

  @override
  Widget build(BuildContext context) {
    final quiz = _quiz;
    if (quiz == null) return const SizedBox.shrink();

    final n = quiz.questionCountNum;
    final perQuestion = n == 0 ? 0 : quiz.maxMarksNum / n;
    final minutes = n * kSecondsPerQuestion / 60;
    final t = Theme.of(context).textTheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(12),
      child: Constrained(
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Read The Instructions of this page carefully', style: t.titleLarge),
                Text('One Step More To Go', style: t.bodySmall),
                const SizedBox(height: 16),
                Text(quiz.title, style: t.headlineSmall),
                const SizedBox(height: 8),
                Text(quiz.description),
                const Divider(height: 32),
                Text('Important Instructions', style: t.headlineSmall),
                const SizedBox(height: 8),
                _bullets([
                  const Text('This Quiz Only for practice purpose.'),
                  Text('You have to submit quiz within ${fmtNum(minutes)} Minutes.'),
                  const Text('You can attempt the quiz any number of time.'),
                  Text('There are ${quiz.numberOfQuetions} question in these quiz.'),
                  Text('Each Question carries ${fmtNum(perQuestion)} Marks.'),
                  const Text('No Negative Marking wrong question.'),
                  const Text('All Question of MCQ Type.'),
                ]),
                const Divider(height: 32),
                Text('Attempting Quiz', style: t.headlineSmall),
                const SizedBox(height: 8),
                _bullets([
                  const Text('Click Start Test button to start the quiz.'),
                  const Text('The time will start the moment you Click the start Test.'),
                  const Text('You Can not resume this quiz,if interrupted due to any reason.'),
                  const Text('Click on next button to move next question.'),
                  const Text('Click on submit Test button on completion of the quiz.'),
                  const Text('Your result is calculated and saved after you submit the exam.'),
                ]),
                const SizedBox(height: 24),
                Center(
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFFFF4081),
                      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
                    ),
                    onPressed: _start,
                    icon: const Icon(Icons.play_arrow),
                    label: const Text('START TEST'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
