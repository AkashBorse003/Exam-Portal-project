import 'package:flutter/material.dart';

import '../../models/category.dart';
import '../../models/quiz.dart';
import '../../services/api_client.dart';
import '../../services/locator.dart';
import '../../widgets/dialogs.dart';
import 'quiz_form.dart';

class AddQuizPage extends StatefulWidget {
  const AddQuizPage({super.key});

  @override
  State<AddQuizPage> createState() => _AddQuizPageState();
}

class _AddQuizPageState extends State<AddQuizPage> {
  List<Category> _categories = [];
  int _formVersion = 0; // bumping this key resets the form after a successful add

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    try {
      final data = await categoryService.getCategories();
      if (mounted) setState(() => _categories = data);
    } on ApiException {
      if (mounted) {
        showAlert(context,
            title: 'Error!!', message: 'error in loading data from server', kind: AlertKind.error);
      }
    }
  }

  Future<void> _add(Quiz quiz) async {
    try {
      await quizService.addQuiz(quiz);
      if (!mounted) return;
      await showAlert(context, title: 'Success', message: 'Quiz is Added', kind: AlertKind.success);
      if (mounted) setState(() => _formVersion++);
    } on ApiException {
      if (mounted) {
        showAlert(context, title: 'error!!', message: 'Error While adding Quiz', kind: AlertKind.error);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return QuizForm(
      key: ValueKey('add-quiz-$_formVersion'),
      heading: 'Add New Quiz',
      submitLabel: 'Add',
      initial: Quiz(active: true),
      categories: _categories,
      onSubmit: _add,
    );
  }
}
