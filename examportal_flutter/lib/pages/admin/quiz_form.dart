import 'package:flutter/material.dart';

import '../../models/category.dart';
import '../../models/quiz.dart';
import '../../widgets/dialogs.dart';
import '../../widgets/responsive.dart';

/// Shared form for "Add Quiz" and "Update Quiz" (the two Angular templates were identical).
class QuizForm extends StatefulWidget {
  const QuizForm({
    super.key,
    required this.heading,
    required this.submitLabel,
    required this.initial,
    required this.categories,
    required this.onSubmit,
  });

  final String heading;
  final String submitLabel;
  final Quiz initial;
  final List<Category> categories;
  final Future<void> Function(Quiz quiz) onSubmit;

  @override
  State<QuizForm> createState() => _QuizFormState();
}

class _QuizFormState extends State<QuizForm> {
  late final _title = TextEditingController(text: widget.initial.title);
  late final _description = TextEditingController(text: widget.initial.description);
  late final _maxMarks = TextEditingController(text: widget.initial.maxMarks);
  late final _numQuestions = TextEditingController(text: widget.initial.numberOfQuetions);
  late final _duration = TextEditingController(text: widget.initial.durationMinutes.toString());
  late final _negative = TextEditingController(text: widget.initial.negativeMarking.toString());
  late final _passPercentage = TextEditingController(text: widget.initial.passPercentage.toString());
  late final _maxAttempts = TextEditingController(text: widget.initial.maxAttempts.toString());
  late final _availableFrom = TextEditingController(text: widget.initial.availableFrom?.toIso8601String() ?? '');
  late final _availableUntil = TextEditingController(text: widget.initial.availableUntil?.toIso8601String() ?? '');
  late bool _shuffle = widget.initial.shuffleQuestions;
  late bool _allowReview = widget.initial.allowReview;
  late bool _active = widget.initial.active;
  late int? _cid = widget.initial.category?.cid;

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _maxMarks.dispose();
    _numQuestions.dispose();
    _duration.dispose();
    _negative.dispose();
    _passPercentage.dispose();
    _maxAttempts.dispose();
    _availableFrom.dispose();
    _availableUntil.dispose();
    super.dispose();
  }

  InputDecoration _dec(String label, String hint) => InputDecoration(
        labelText: label,
        hintText: hint,
        border: const OutlineInputBorder(),
      );

  Future<void> _submit() async {
    if (_title.text.trim().isEmpty) {
      showSnack(context, 'Title Required !!');
      return;
    }
    final quiz = Quiz(
      qid: widget.initial.qid,
      title: _title.text.trim(),
      description: _description.text.trim(),
      maxMarks: _maxMarks.text.trim(),
      numberOfQuetions: _numQuestions.text.trim(),
      active: _active,
      category: Category(cid: _cid, title: ''),
      durationMinutes: int.tryParse(_duration.text) ?? 0,
      negativeMarking: double.tryParse(_negative.text) ?? 0,
      passPercentage: double.tryParse(_passPercentage.text) ?? 0,
      maxAttempts: int.tryParse(_maxAttempts.text) ?? 0,
      shuffleQuestions: _shuffle,
      allowReview: _allowReview,
      availableFrom: DateTime.tryParse(_availableFrom.text.trim()),
      availableUntil: DateTime.tryParse(_availableUntil.text.trim()),
    );
    await widget.onSubmit(quiz);
  }

  @override
  Widget build(BuildContext context) {
    // A DropdownButton asserts if its value is not among the items.
    final validCid = widget.categories.any((c) => c.cid == _cid) ? _cid : null;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(8),
      child: Constrained(
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(widget.heading, style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 20),
                TextField(controller: _title, decoration: _dec('Enter Title', 'Enter Here')),
                const SizedBox(height: 16),
                TextField(
                  controller: _description,
                  minLines: 3,
                  maxLines: 6,
                  decoration: _dec('Enter Description', 'Enter Here'),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _maxMarks,
                  keyboardType: TextInputType.number,
                  decoration: _dec('Maximum Marks', 'Maximum Marks'),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _numQuestions,
                  keyboardType: TextInputType.number,
                  decoration: _dec('Number Of Question', 'Number Of Quetion'),
                ),
                const SizedBox(height: 16),
                TextField(controller: _duration, keyboardType: TextInputType.number, decoration: _dec('Duration in minutes (0 = automatic)', 'e.g. 60')),
                const SizedBox(height: 16),
                TextField(controller: _negative, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: _dec('Negative marks per wrong answer', 'e.g. 0.25')),
                const SizedBox(height: 16),
                TextField(controller: _passPercentage, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: _dec('Pass percentage (0 = no pass threshold)', 'e.g. 40')),
                const SizedBox(height: 16),
                TextField(controller: _maxAttempts, keyboardType: TextInputType.number, decoration: _dec('Maximum attempts (0 = unlimited)', 'e.g. 2')),
                SwitchListTile(contentPadding: EdgeInsets.zero, title: const Text('Shuffle questions'), value: _shuffle, onChanged: (v) => setState(() => _shuffle = v)),
                SwitchListTile(contentPadding: EdgeInsets.zero, title: const Text('Allow result review'), value: _allowReview, onChanged: (v) => setState(() => _allowReview = v)),
                const SizedBox(height: 12),
                TextField(controller: _availableFrom, decoration: _dec('Available from (ISO date/time; optional)', '2026-12-15T09:00:00')),
                const SizedBox(height: 12),
                TextField(controller: _availableUntil, decoration: _dec('Available until (ISO date/time; optional)', '2026-12-15T12:00:00')),
                const SizedBox(height: 8),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Publish Status'),
                  value: _active,
                  onChanged: (v) => setState(() => _active = v),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<int>(
                  // ignore: deprecated_member_use
                  value: validCid,
                  decoration: _dec('Category', ''),
                  items: [
                    for (final c in widget.categories)
                      DropdownMenuItem<int>(value: c.cid, child: Text(c.title)),
                  ],
                  onChanged: (v) => setState(() => _cid = v),
                ),
                const SizedBox(height: 24),
                Center(
                  child: FilledButton(
                    style: FilledButton.styleFrom(backgroundColor: const Color(0xFFFF4081)),
                    onPressed: _submit,
                    child: Text(widget.submitLabel),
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
