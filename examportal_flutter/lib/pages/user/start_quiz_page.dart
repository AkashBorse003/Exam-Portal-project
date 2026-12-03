import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:go_router/go_router.dart';

import '../../constants.dart';
import '../../models/question.dart';
import '../../models/quiz_result.dart';
import '../../services/api_client.dart';
import '../../services/locator.dart';
import '../../widgets/dialogs.dart';
import '../../widgets/nav_bar.dart';
import '../../widgets/responsive.dart';

/// Port of StartComponent: the actual exam screen.
///  - loads the questions, starts a countdown (kSecondsPerQuestion per question)
///  - auto-submits when the timer reaches 0
///  - back navigation is blocked while the exam is running (Angular's preventBackButton)
///  - shows marks / correct / attempted after submit
class StartQuizPage extends StatefulWidget {
  const StartQuizPage({super.key, required this.qid});
  final int qid;

  @override
  State<StartQuizPage> createState() => _StartQuizPageState();
}

class _StartQuizPageState extends State<StartQuizPage> with WidgetsBindingObserver {
  List<Question>? _questions; // null while loading
  Timer? _timer;
  Timer? _autosaveTimer;
  bool _savingProgress = false;
  int _remaining = 0;
  int _total = 1;

  bool _submitted = false;
  bool _submitting = false;
  int? _attemptId;
  QuizResult? _result;
  String _quizTitle = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadQuestions();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _autosaveTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final id = _attemptId;
    if (id == null || _submitted || _submitting) return;
    if (state == AppLifecycleState.paused || state == AppLifecycleState.inactive || state == AppLifecycleState.detached) {
      proctoringService.record(id, 'APP_BACKGROUND', details: 'Application entered $state').catchError((_) {});
    } else if (state == AppLifecycleState.resumed) {
      proctoringService.record(id, 'APP_RESUMED', details: 'Application resumed').catchError((_) {});
    }
  }

  Future<void> _loadQuestions() async {
    try {
      // The backend creates and stores the attempt, selects the exact question set,
      // and returns only student-safe question data (never the correct answers).
      Map<String, dynamic> payload;
      var resumed = false;
      try {
        payload = await examService.resumeExam(widget.qid);
        resumed = true;
      } on ApiException catch (error) {
        // 404 means there is no saved attempt; other failures must not silently start a new exam.
        if (error.statusCode != 404 && error.statusCode != 410) rethrow;
        final session = await examService.startExam(widget.qid);
        payload = <String, dynamic>{
          'attemptId': session.attemptId,
          'quizId': session.quizId,
          'quizTitle': session.quizTitle,
          'startedAt': session.startedAt?.toIso8601String(),
          'expiresAt': session.expiresAt?.toIso8601String(),
          'secondsAllowed': session.secondsAllowed,
          'questions': session.questions.map((q) => <String, dynamic>{'quesid': q.quesid, 'content': q.content, 'option1': q.option1, 'option2': q.option2, 'option3': q.option3, 'option4': q.option4, 'questionType': q.questionType, 'difficulty': q.difficulty, 'marks': q.marks, 'tags': q.tags, 'sectionName': q.sectionName, 'shuffleOptions': q.shuffleOptions}).toList(),
          'answers': <String, dynamic>{},
        };
      }
      final data = ((payload['questions'] as List?) ?? [])
          .map((item) => Question.fromJson(Map<String, dynamic>.from(item as Map)))
          .toList();
      final saved = Map<String, dynamic>.from((payload['answers'] as Map?) ?? {});
      for (final q in data) {
        q.givenAnswer = (saved['${q.quesid}'] ?? '').toString();
      }
      final expiry = DateTime.tryParse((payload['expiresAt'] ?? '').toString());
      final secondsLeft = expiry == null ? 0 : expiry.difference(DateTime.now()).inSeconds;
      if (!mounted) return;
      setState(() {
        _attemptId = (payload['attemptId'] as num).toInt();
        _questions = data;
        _quizTitle = (payload['quizTitle'] ?? '').toString();
        _total = resumed ? (expiry == null ? secondsLeft : DateTime.tryParse((payload['expiresAt'] ?? '').toString())!.difference(DateTime.tryParse((payload['startedAt'] ?? '').toString()) ?? DateTime.now()).inSeconds) : (payload['secondsAllowed'] as num?)?.toInt() ?? secondsLeft;
        _remaining = secondsLeft > 0 ? secondsLeft : 0;
      });
      if (data.isNotEmpty && _remaining > 0) {
        _startTimer();
        _startAutosave();
      }
    } on ApiException {
      if (mounted) {
        setState(() => _questions = []);
        showAlert(context,
            title: 'Error', message: 'Error Loading question of quiz', kind: AlertKind.error);
      }
    }
  }

  void _startAutosave() {
    _autosaveTimer?.cancel();
    _autosaveTimer = Timer.periodic(const Duration(seconds: 5), (_) async {
      final id = _attemptId;
      final questions = _questions;
      if (id == null || questions == null || _submitted || _submitting || _savingProgress) return;
      _savingProgress = true;
      try { await examService.saveProgress(id, questions); } catch (_) { /* final submit remains authoritative */ }
      _savingProgress = false;
    });
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      setState(() => _remaining--);
      if (_remaining <= 0) {
        t.cancel();
        _submitExam(); // server validates the attempt and calculates the result
      }
    });
  }

  String get _formattedTimer {
    final r = _remaining < 0 ? 0 : _remaining;
    final mm = r ~/ 60;
    final ss = r - mm * 60;
    return '$mm min : $ss sec';
  }

  Future<void> _submitQuiz() async {
    final ok = await showConfirm(context, title: 'Do you want to submit the quiz?', confirmText: 'Submit');
    if (ok) await _submitExam();
  }

  Future<void> _submitExam() async {
    final questions = _questions;
    final attemptId = _attemptId;
    if (_submitted || _submitting || questions == null || questions.isEmpty || attemptId == null) return;
    _timer?.cancel();
    _autosaveTimer?.cancel();
    setState(() => _submitting = true);
    try {
      // The client sends only question IDs and selected options. Marks and correctness
      // are calculated by Spring Boot using the stored attempt question set.
      final result = await examService.submitExam(attemptId, questions);
      if (!mounted) return;
      setState(() {
        _result = result;
        _submitted = true;
        _submitting = false;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() => _submitting = false);
      showAlert(context,
          title: 'Submission failed',
          message: error.message,
          kind: AlertKind.error);
    } catch (error) {
      if (!mounted) return;
      setState(() => _submitting = false);
      showAlert(context,
          title: 'Submission failed',
          message: 'Could not submit this exam. Please check your connection and try again.',
          kind: AlertKind.error);
    }
  }

  void _goToResult() {
    final result = _result;
    if (result == null) return;
    context.go('/result', extra: result);
  }

  // ------------------------------------------------------------------ UI

  @override
  Widget build(BuildContext context) {
    // Block back navigation (Android back / browser back) while the exam is running.
    return PopScope(
      canPop: _submitted || (_questions?.isEmpty ?? false),
      child: PageScaffold(body: _body(context)),
    );
  }

  Widget _body(BuildContext context) {
    final questions = _questions;
    if (questions == null) return const SizedBox.shrink();

    if (questions.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('There are no questions in this quiz yet.', style: TextStyle(fontSize: 20)),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => context.go('/user-dashboard/0'),
              child: const Text('HOME'),
            ),
          ],
        ),
      );
    }

    if (_submitted) return _resultCard(context);

    if (isWide(context)) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: _questionList(context, questions)),
          SizedBox(
            width: 280,
            child: Padding(
              padding: const EdgeInsets.only(top: 62, right: 12),
              child: _timerCard(context),
            ),
          ),
        ],
      );
    }
    return Column(
      children: [
        _compactTimer(),
        Expanded(child: _questionList(context, questions)),
      ],
    );
  }

  Widget _questionList(BuildContext context, List<Question> questions) {
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        Text(_quizTitle,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        for (int i = 0; i < questions.length; i++) _questionCard(i, questions[i]),
        const SizedBox(height: 12),
        Center(
          child: FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFFF4081),
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
            ),
            onPressed: _submitting ? null : _submitQuiz,
            icon: const Icon(Icons.check),
            label: Text(_submitting ? 'SUBMITTING...' : 'SUBMIT QUIZ'),
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  void _selectOption(Question question, String option) {
    if (question.questionType != 'MULTIPLE_SELECT') {
      question.givenAnswer = option;
      return;
    }
    final selected = question.givenAnswer.split(',').where((v) => v.trim().isNotEmpty).map((v) => v.trim()).toSet();
    if (!selected.add(option)) selected.remove(option);
    question.givenAnswer = selected.join(',');
  }

  Widget _questionCard(int i, Question q) {
    final options = q.options.where((o) => o.trim().isNotEmpty).toList();
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Q${i + 1}. ', style: const TextStyle(fontWeight: FontWeight.bold)),
                Expanded(child: Html(data: q.content)),
              ],
            ),
            if (q.sectionName.trim().isNotEmpty) Padding(padding: const EdgeInsets.only(top: 6), child: Text('Section: ${q.sectionName}', style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.blueGrey))),
            const Divider(),
            const SizedBox(height: 4),
            if (['SHORT_ANSWER', 'FILL_BLANK', 'ESSAY', 'DESCRIPTIVE'].contains(q.questionType))
              TextFormField(
                initialValue: q.givenAnswer,
                decoration: const InputDecoration(labelText: 'Your answer', border: OutlineInputBorder()),
                onChanged: (value) => q.givenAnswer = value,
              )
            else LayoutBuilder(builder: (context, c) {
              final w = c.maxWidth >= 560 ? (c.maxWidth - 12) / 2 : c.maxWidth;
              return Wrap(
                spacing: 12,
                runSpacing: 4,
                children: [
                  for (final o in options)
                    SizedBox(
                      width: w,
                      child: _OptionTile(
                        text: o,
                        selected: q.questionType == 'MULTIPLE_SELECT' ? q.givenAnswer.split(',').map((v) => v.trim()).contains(o) : q.givenAnswer == o,
                        onTap: () => setState(() => _selectOption(q, o)),
                      ),
                    ),
                ],
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _timerCard(BuildContext context) {
    final fraction = _total == 0 ? 0.0 : (_remaining / _total).clamp(0.0, 1.0);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Timer', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 4),
            const Text.rich(TextSpan(children: [
              TextSpan(text: 'Quiz will automatically submitted when timer reaches to '),
              TextSpan(text: '0.0', style: TextStyle(fontWeight: FontWeight.bold)),
            ]), style: TextStyle(fontSize: 12, color: Colors.black54)),
            const SizedBox(height: 16),
            Center(
              child: Text(_formattedTimer,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 16),
            Center(
              child: SizedBox(
                width: 100,
                height: 100,
                child: CircularProgressIndicator(
                  value: fraction,
                  strokeWidth: 8,
                  color: const Color(0xFFFF4081),
                ),
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Widget _compactTimer() {
    final fraction = _total == 0 ? 0.0 : (_remaining / _total).clamp(0.0, 1.0);
    return Material(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Timer', style: TextStyle(fontWeight: FontWeight.bold)),
                Text(_formattedTimer, style: const TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 6),
            LinearProgressIndicator(value: fraction, color: const Color(0xFFFF4081)),
          ],
        ),
      ),
    );
  }

  Widget _resultCard(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Constrained(
        maxWidth: 560,
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Text('Quiz Result', style: t.headlineSmall),
                const SizedBox(height: 8),
                Chip(label: Text(_result?.passed == true ? 'PASSED' : 'NOT PASSED')),
                const SizedBox(height: 8),
                Chip(label: Text(_result?.passed == true ? 'PASSED' : 'NOT PASSED')), 
                const Divider(height: 32),
                Text('Marks Obtained: ${fmtNum(_result?.marks ?? 0)} / ${fmtNum(_result?.maxMarks ?? 0)}', style: t.headlineSmall),
                const SizedBox(height: 12),
                Text('Correct Answers: ${_result?.correctAnswers ?? 0}', style: t.headlineSmall),
                const SizedBox(height: 12),
                Text('Incorrect Answers: ${_result?.incorrectAnswers ?? 0}', style: t.headlineSmall),
                const SizedBox(height: 8),
                Text('Questions Attempted: ${_result?.attempted ?? 0} / ${_result?.totalQuestions ?? 0}', style: t.headlineSmall),
                const SizedBox(height: 8),
                Text('Percentage: ${fmtNum(_result?.percentage ?? 0)}%', style: t.headlineSmall),
                const Divider(height: 32),
                Wrap(
                  spacing: 12,
                  children: [
                    FilledButton(
                      style: FilledButton.styleFrom(backgroundColor: const Color(0xFFFF4081)),
                      onPressed: _goToResult,
                      child: const Text('VIEW RESULT'),
                    ),
                    FilledButton(
                      style: FilledButton.styleFrom(backgroundColor: const Color(0xFFFF4081)),
                      onPressed: () => context.go('/user-dashboard/0'),
                      child: const Text('HOME'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A radio-button-style row. (Hand-rolled instead of RadioListTile so it works the same on
/// every Flutter version - Radio's API changed in 3.32+.)
class _OptionTile extends StatelessWidget {
  const _OptionTile({required this.text, required this.selected, required this.onTap});
  final String text;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? Theme.of(context).colorScheme.primary : Colors.black54;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        child: Row(
          children: [
            Icon(selected ? Icons.radio_button_checked : Icons.radio_button_unchecked, color: color),
            const SizedBox(width: 10),
            Expanded(child: Text(text)),
          ],
        ),
      ),
    );
  }
}
