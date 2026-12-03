import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:go_router/go_router.dart';

import '../../models/question.dart';
import '../../services/api_client.dart';
import '../../services/locator.dart';
import '../../widgets/dialogs.dart';

class ViewQuestionsPage extends StatefulWidget {
  const ViewQuestionsPage({super.key, required this.qid, required this.qtitle});
  final int qid;
  final String qtitle;

  @override
  State<ViewQuestionsPage> createState() => _ViewQuestionsPageState();
}

class _ViewQuestionsPageState extends State<ViewQuestionsPage> {
  List<Question> _questions = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final data = await questionService.getQuestionsOfQuiz(widget.qid);
      if (mounted) setState(() => _questions = data);
    } on ApiException {
      // Angular only logged this; surface it as a snackbar instead.
      if (mounted) showSnack(context, 'Error in loading questions');
    }
  }

  Future<void> _delete(Question q) async {
    final ok = await showConfirm(context,
        title: 'Are You Sure, Want to delete question', confirmText: 'Delete');
    if (!ok) return;
    try {
      await questionService.deleteQuestion(q.quesid!);
      if (!mounted) return;
      showSnack(context, 'Question Deleted');
      setState(() => _questions.removeWhere((x) => x.quesid == q.quesid));
    } on ApiException {
      if (mounted) showSnack(context, 'Error In Deleting Question');
    }
  }

  Widget _option(String n, String text) => SizedBox(
        width: 280,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Text.rich(TextSpan(children: [
            TextSpan(text: '$n. ', style: const TextStyle(fontWeight: FontWeight.bold)),
            TextSpan(text: text),
          ])),
        ),
      );

  @override
  Widget build(BuildContext context) {
    const pink = Color(0xFFFF4081);
    final btn = FilledButton.styleFrom(backgroundColor: pink);

    return ListView(
      padding: const EdgeInsets.all(8),
      children: [
        const SizedBox(height: 12),
        Text('Questions Of ${widget.qtitle} --',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        Center(
          child: FilledButton(
            style: btn,
            onPressed: () => context
                .go('/admin/add-question/${widget.qid}/${Uri.encodeComponent(widget.qtitle)}'),
            child: const Text('Add Question'),
          ),
        ),
        for (int i = 0; i < _questions.length; i++)
          Card(
            margin: const EdgeInsets.only(top: 20),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Q${i + 1}.', style: const TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(width: 20),
                      Expanded(child: Html(data: _questions[i].content)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    children: [
                      _option('1', _questions[i].option1),
                      _option('2', _questions[i].option2),
                      _option('3', _questions[i].option3),
                      _option('4', _questions[i].option4),
                    ],
                  ),
                  const Divider(),
                  const SizedBox(height: 8),
                  Text.rich(TextSpan(children: [
                    const TextSpan(
                        text: 'Correct Answer :- ', style: TextStyle(fontWeight: FontWeight.bold)),
                    TextSpan(text: _questions[i].answer),
                  ])),
                  const SizedBox(height: 12),
                  Align(
                    alignment: Alignment.centerRight,
                    child: Wrap(
                      spacing: 8,
                      children: [
                        FilledButton(
                          style: btn,
                          onPressed: () => context.go('/admin/question/${_questions[i].quesid}'),
                          child: const Text('UPDATE'),
                        ),
                        FilledButton(
                          style: btn,
                          onPressed: () => _delete(_questions[i]),
                          child: const Text('DELETE'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        const SizedBox(height: 20),
      ],
    );
  }
}
