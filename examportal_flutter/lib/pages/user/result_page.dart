
import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:go_router/go_router.dart';

import '../../constants.dart';
import '../../models/quiz_result.dart';
import '../../services/locator.dart';
import '../../widgets/responsive.dart';

class ResultPage extends StatefulWidget {
  const ResultPage({super.key, this.result});

  final QuizResult? result;

  @override
  State<ResultPage> createState() => _ResultPageState();
}

class _ResultPageState extends State<ResultPage> {
  List<Map<String, dynamic>>? _review;
  bool _loadingReview = false;
  String? _reviewError;

  Future<void> _loadReview() async {
    final id = widget.result?.resultId;
    if (id == null) return;

    setState(() {
      _loadingReview = true;
      _reviewError = null;
    });

    try {
      final data = await resultService.getMyReview(id);

      if (!mounted) return;

      setState(() {
        _review = (data as List)
            .map((e) => Map<String, dynamic>.from(e as Map))
            .toList();
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _reviewError = e.toString());
    } finally {
      if (mounted) {
        setState(() => _loadingReview = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final r = widget.result;

    Widget line(String label, String value) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 7),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 155,
                child: Text(
                  label,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
              Expanded(child: Text(value)),
            ],
          ),
        );

    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Constrained(
          maxWidth: 720,
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Exam Result', style: t.headlineSmall),
                  const Divider(height: 32),

                  if (r == null)
                    const Text('No result to show. Complete an exam first.')
                  else ...[
                    Text(r.quizTitle, style: t.titleLarge),
                    const SizedBox(height: 8),
                    Chip(
                      label: Text(r.pendingGrading ? 'PENDING MANUAL GRADING' : (r.passed ? 'PASSED' : 'NOT PASSED')),
                    ),
                    const SizedBox(height: 8),

                    line('Result ID', r.resultId?.toString() ?? '-'),
                    line(
                      'Marks obtained',
                      '${fmtNum(r.marks)} / ${fmtNum(r.maxMarks)}',
                    ),
                    line('Percentage', '${fmtNum(r.percentage)}%'),
                    if (r.pendingGrading) line('Grading status', 'Your descriptive answers are awaiting manual grading.'),
                    line('Correct answers', '${r.correctAnswers}'),
                    line('Incorrect answers', '${r.incorrectAnswers}'),
                    line(
                      'Attempted',
                      '${r.attempted} of ${r.totalQuestions}',
                    ),
                    line(
                      'Unanswered',
                      '${r.totalQuestions - r.attempted}',
                    ),
                    line(
                      'Submitted at',
                      r.submittedAt?.toLocal().toString() ?? '-',
                    ),

                    const Divider(height: 32),

                    if (r.reviewAllowed && _review == null)
                      Center(
                        child: OutlinedButton.icon(
                          onPressed: _loadingReview ? null : _loadReview,
                          icon: _loadingReview
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.fact_check),
                          label: Text(
                            _loadingReview
                                ? 'Loading review...'
                                : 'Review answers',
                          ),
                        ),
                      ),

                    if (_reviewError != null)
                      Text(
                        _reviewError!,
                        style: const TextStyle(color: Colors.red),
                      ),

                    if (_review != null) ...[
                      Text(
                        'Question-wise review',
                        style: t.titleLarge,
                      ),
                      const SizedBox(height: 12),
                      for (var i = 0; i < _review!.length; i++)
                        _reviewCard(i, _review![i]),
                    ],
                  ],

                  const SizedBox(height: 24),

                  Center(
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFFFF4081),
                      ),
                      onPressed: () => context.go('/user-dashboard/0'),
                      child: const Text('HOME'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _reviewCard(int index, Map<String, dynamic> item) {
    final correct = item['correct'] == true;
    final manual = item['manualGradingRequired'] == true;
    final graded = item['graded'] == true;

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Question ${index + 1}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                Icon(
                  manual ? (graded ? Icons.rate_review : Icons.pending_actions) : (correct ? Icons.check_circle : Icons.cancel),
                  color: manual ? Colors.orange : (correct ? Colors.green : Colors.red),
                ),
              ],
            ),
            Html(data: (item['content'] ?? '').toString()),
            Text(
              'Your answer: ${(item['selectedAnswer'] ?? '').toString().isEmpty ? 'Not answered' : item['selectedAnswer']}',
            ),
            if (manual)
              Text(graded ? 'Manual marks awarded: ${item['awardedMarks'] ?? 0}' : 'Awaiting manual grading')
            else
              Text('Correct answer: ${(item['correctAnswer'] ?? '').toString()}'),
            if ((item['gradingFeedback'] ?? '').toString().isNotEmpty)
              Text('Grader feedback: ${item['gradingFeedback']}'),
            if ((item['explanation'] ?? '').toString().isNotEmpty) ...[
              const SizedBox(height: 6),
              Text('Explanation: ${item['explanation']}'),
            ],
          ],
        ),
      ),
    );
  }
}