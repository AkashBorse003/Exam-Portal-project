import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../models/question.dart';
import '../../services/api_client.dart';
import '../../services/locator.dart';
import '../../widgets/dialogs.dart';
import 'question_form.dart';

class UpdateQuestionPage extends StatefulWidget {
  const UpdateQuestionPage({super.key, required this.quesid});
  final int quesid;

  @override
  State<UpdateQuestionPage> createState() => _UpdateQuestionPageState();
}

class _UpdateQuestionPageState extends State<UpdateQuestionPage> {
  Question? _question;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final q = await questionService.getSingleQuestion(widget.quesid);
      if (mounted) setState(() => _question = q);
    } on ApiException {
      if (mounted) showSnack(context, 'Error in loading question');
    }
  }

  Future<void> _update(Question q) async {
    try {
      await questionService.updateQuestion(q);
      if (!mounted) return;
      await showAlert(context,
          title: 'Success', message: 'Data Updated Successfully!!', kind: AlertKind.success);
      if (!mounted) return;
      // The Angular version navigated to the literal path '/admin/view-question/qid' (a bug).
      // Go back to the question list of the quiz this question belongs to.
      final quiz = q.quiz;
      if (quiz?.qid != null) {
        context.go('/admin/view-question/${quiz!.qid}/${Uri.encodeComponent(quiz.title)}');
      } else {
        context.go('/admin/view-quizes');
      }
    } on ApiException {
      if (mounted) {
        showAlert(context, title: 'Error', message: 'Error In Updating question!!', kind: AlertKind.error);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final q = _question;
    if (q == null) return const SizedBox.shrink();
    return QuestionForm(
      heading: 'Update Question',
      submitLabel: 'UPDATE',
      initial: q,
      onSubmit: _update,
    );
  }
}
