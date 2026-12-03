import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../models/category.dart';
import '../../models/quiz.dart';
import '../../services/api_client.dart';
import '../../services/locator.dart';
import '../../widgets/dialogs.dart';
import 'quiz_form.dart';

class UpdateQuizPage extends StatefulWidget {
  const UpdateQuizPage({super.key, required this.qid});
  final int qid;

  @override
  State<UpdateQuizPage> createState() => _UpdateQuizPageState();
}

class _UpdateQuizPageState extends State<UpdateQuizPage> {
  Quiz? _quiz;
  List<Category> _categories = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final quiz = await quizService.getSingleQuiz(widget.qid);
      final cats = await categoryService.getCategories();
      if (mounted) {
        setState(() {
          _quiz = quiz;
          _categories = cats;
        });
      }
    } on ApiException {
      if (mounted) showAlert(context, title: 'Error', message: 'error in loading quiz', kind: AlertKind.error);
    }
  }

  Future<void> _update(Quiz quiz) async {
    try {
      await quizService.updateQuiz(quiz);
      if (!mounted) return;
      await showAlert(context,
          title: 'success', message: 'Quiz Update Successfully!!', kind: AlertKind.success);
      if (mounted) context.go('/admin/view-quizes');
    } on ApiException {
      if (mounted) {
        showAlert(context, title: 'Error', message: 'Error In Updating quiz!!', kind: AlertKind.error);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final quiz = _quiz;
    if (quiz == null) return const SizedBox.shrink();
    return QuizForm(
      heading: 'Update Quiz',
      submitLabel: 'UPDATE',
      initial: quiz,
      categories: _categories,
      onSubmit: _update,
    );
  }
}
