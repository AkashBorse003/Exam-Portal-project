import 'package:flutter/material.dart';

import '../../models/question.dart';
import '../../models/quiz.dart';
import '../../services/api_client.dart';
import '../../services/locator.dart';
import '../../widgets/dialogs.dart';
import 'question_form.dart';

class AddQuestionPage extends StatefulWidget {
  const AddQuestionPage({super.key, required this.qid, required this.qtitle});
  final int qid;
  final String qtitle;

  @override
  State<AddQuestionPage> createState() => _AddQuestionPageState();
}

class _AddQuestionPageState extends State<AddQuestionPage> {
  int _formVersion = 0;

  Future<void> _add(Question q) async {
    try {
      await questionService.addQuestion(q);
      if (!mounted) return;
      await showAlert(context,
          title: 'Success', message: 'Question Added Successfully!!', kind: AlertKind.success);
      if (mounted) setState(() => _formVersion++); // clears the form
    } on ApiException {
      if (mounted) {
        showAlert(context, title: 'Error', message: 'Error In Adding Question', kind: AlertKind.error);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return QuestionForm(
      key: ValueKey('add-question-$_formVersion'),
      heading: 'Adding Question To ${widget.qtitle}',
      submitLabel: 'Add',
      initial: Question(quiz: Quiz(qid: widget.qid, title: widget.qtitle)),
      onSubmit: _add,
    );
  }
}
