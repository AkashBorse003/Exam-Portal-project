import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';

import '../../models/question.dart';
import '../../widgets/dialogs.dart';
import '../../widgets/responsive.dart';

/// Shared form for "Add Question" and "Update Question".
///
/// The Angular app used CKEditor for the question text and stored/rendered it as HTML.
/// Here the content is a multi-line field that accepts HTML (e.g. `<b>bold</b>`,
/// `<code>x</code>`, `<img src=...>`) with a live preview underneath, so questions
/// created in the old web app render the same way.
class QuestionForm extends StatefulWidget {
  const QuestionForm({
    super.key,
    required this.heading,
    required this.submitLabel,
    required this.initial,
    required this.onSubmit,
  });

  final String heading;
  final String submitLabel;
  final Question initial;
  final Future<void> Function(Question q) onSubmit;

  @override
  State<QuestionForm> createState() => _QuestionFormState();
}

class _QuestionFormState extends State<QuestionForm> {
  late final _content = TextEditingController(text: widget.initial.content);
  late final _o1 = TextEditingController(text: widget.initial.option1);
  late final _o2 = TextEditingController(text: widget.initial.option2);
  late final _o3 = TextEditingController(text: widget.initial.option3);
  late final _o4 = TextEditingController(text: widget.initial.option4);
  late final _explanation = TextEditingController(text: widget.initial.explanation);
  late final _marks = TextEditingController(text: widget.initial.marks.toString());
  late final _tags = TextEditingController(text: widget.initial.tags);
  late final _section = TextEditingController(text: widget.initial.sectionName);
  late bool _shuffleOptions = widget.initial.shuffleOptions;
  late String _type = widget.initial.questionType;
  late String _difficulty = widget.initial.difficulty;
  late String _answer = widget.initial.answer;
  late final _answerController = TextEditingController(text: widget.initial.answer);

  @override
  void initState() {
    super.initState();
    // refresh the preview + answer dropdown while typing
    for (final c in [_content, _o1, _o2, _o3, _o4, _explanation, _marks, _tags, _section, _answerController]) {
      c.addListener(() => setState(() {}));
    }
  }

  @override
  void dispose() {
    for (final c in [_content, _o1, _o2, _o3, _o4, _explanation, _marks, _tags, _answerController]) {
      c.dispose();
    }
    super.dispose();
  }

  List<String> get _options {
    final all = [_o1.text, _o2.text, _o3.text, _o4.text].where((t) => t.trim().isNotEmpty);
    return all.toSet().toList(); // de-duplicated: a dropdown can't hold two equal values
  }

  Future<void> _submit() async {
    if (_content.text.trim().isEmpty) {
      showSnack(context, 'Question content is required');
      return;
    }
    final textTypes = ['SHORT_ANSWER', 'FILL_BLANK', 'ESSAY', 'DESCRIPTIVE'];
    final isTextType = textTypes.contains(_type);
    final isManual = _type == 'ESSAY' || _type == 'DESCRIPTIVE';
    if (!isTextType && (_o1.text.trim().isEmpty || _o2.text.trim().isEmpty)) {
      showSnack(context, 'Option 1 and Option 2 are required');
      return;
    }
    if (!isManual && _answer.isEmpty) {
      showSnack(context, 'Please select the correct answer');
      return;
    }
    final q = Question(
      quesid: widget.initial.quesid,
      content: _content.text,
      option1: _o1.text,
      option2: _o2.text,
      option3: _o3.text,
      option4: _o4.text,
      answer: isManual ? '' : _answer,
      quiz: widget.initial.quiz,
      rawQuiz: widget.initial.rawQuiz,
      explanation: _explanation.text.trim(),
      questionType: _type,
      difficulty: _difficulty,
      marks: double.tryParse(_marks.text) ?? 1,
      tags: _tags.text.trim(),
      sectionName: _section.text.trim(),
      shuffleOptions: _shuffleOptions,
    );
    await widget.onSubmit(q);
  }

  InputDecoration _dec(String label) => InputDecoration(
        labelText: label,
        hintText: 'Enter here',
        border: const OutlineInputBorder(),
      );

  Widget _optionRow(TextEditingController a, String la, TextEditingController b, String lb) {
    return LayoutBuilder(builder: (context, c) {
      final fa = TextField(controller: a, decoration: _dec(la));
      final fb = TextField(controller: b, decoration: _dec(lb));
      if (c.maxWidth < 520) {
        return Column(children: [fa, const SizedBox(height: 16), fb]);
      }
      return Row(children: [
        Expanded(child: fa),
        const SizedBox(width: 16),
        Expanded(child: fb),
      ]);
    });
  }

  @override
  Widget build(BuildContext context) {
    final options = _options;
    final answerValue = options.contains(_answer) ? _answer : null;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(8),
      child: Constrained(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 12),
            Text(widget.heading, style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Enter the detail of the question',
                        style: TextStyle(color: Colors.black54)),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _content,
                      minLines: 4,
                      maxLines: 10,
                      decoration: const InputDecoration(
                        labelText: 'Write question content (HTML allowed)',
                        hintText: 'Write Your Question Here !',
                        border: OutlineInputBorder(),
                        alignLabelWithHint: true,
                      ),
                    ),
                    if (_content.text.trim().isNotEmpty) ...[
                      const SizedBox(height: 8),
                      const Text('Preview', style: TextStyle(color: Colors.black54, fontSize: 12)),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey.shade300),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Html(data: _content.text),
                      ),
                    ],
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      value: _type,
                      decoration: const InputDecoration(labelText: 'Question type', border: OutlineInputBorder()),
                      items: const [
                        DropdownMenuItem(value: 'SINGLE_CHOICE', child: Text('Single choice')),
                        DropdownMenuItem(value: 'MULTIPLE_SELECT', child: Text('Multiple select (comma-separated correct answers)')),
                        DropdownMenuItem(value: 'TRUE_FALSE', child: Text('True / False')),
                        DropdownMenuItem(value: 'SHORT_ANSWER', child: Text('Short answer (exact match)')),
                        DropdownMenuItem(value: 'FILL_BLANK', child: Text('Fill in the blank')),
                        DropdownMenuItem(value: 'ESSAY', child: Text('Essay (manual grading)')),
                        DropdownMenuItem(value: 'DESCRIPTIVE', child: Text('Descriptive (manual grading)')),
                      ],
                      onChanged: (v) => setState(() => _type = v ?? 'SINGLE_CHOICE'),
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      value: _difficulty,
                      decoration: const InputDecoration(labelText: 'Difficulty', border: OutlineInputBorder()),
                      items: const [DropdownMenuItem(value: 'EASY', child: Text('Easy')), DropdownMenuItem(value: 'MEDIUM', child: Text('Medium')), DropdownMenuItem(value: 'HARD', child: Text('Hard'))],
                      onChanged: (v) => setState(() => _difficulty = v ?? 'MEDIUM'),
                    ),
                    const SizedBox(height: 16),
                    TextField(controller: _marks, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: _dec('Question marks')),
                    const SizedBox(height: 16),
                    TextField(controller: _tags, decoration: _dec('Tags (comma separated)')),
                    const SizedBox(height: 16),
                    TextField(controller: _section, decoration: _dec('Section name (optional; e.g. Aptitude, Reasoning)')),
                    SwitchListTile(contentPadding: EdgeInsets.zero, title: const Text('Shuffle answer options for each exam'), value: _shuffleOptions, onChanged: (v) => setState(() => _shuffleOptions = v)),
                    const SizedBox(height: 16),
                    TextField(controller: _explanation, minLines: 2, maxLines: 5, decoration: _dec('Explanation (shown during review)')),
                    const SizedBox(height: 16),
                    if (!['SHORT_ANSWER', 'FILL_BLANK', 'ESSAY', 'DESCRIPTIVE'].contains(_type)) _optionRow(_o1, 'Enter option1', _o2, 'Enter option2'),
                    const SizedBox(height: 16),
                    if (!['SHORT_ANSWER', 'FILL_BLANK', 'ESSAY', 'DESCRIPTIVE'].contains(_type)) _optionRow(_o3, 'Enter option3', _o4, 'Enter option4'),
                    const SizedBox(height: 16),
                    if (_type == 'ESSAY' || _type == 'DESCRIPTIVE')
                      const Padding(padding: EdgeInsets.symmetric(vertical: 8), child: Text('Student responses will be queued for admin manual grading.'))
                    else if (_type == 'SHORT_ANSWER' || _type == 'FILL_BLANK' || _type == 'MULTIPLE_SELECT')
                      TextField(
                        controller: _answerController,
                        decoration: _dec(_type == 'MULTIPLE_SELECT' ? 'Correct answers (comma separated; use exact option text)' : 'Expected answer'),
                        onChanged: (v) => _answer = v,
                      )
                    else DropdownButtonFormField<String>(
                      // ignore: deprecated_member_use
                      value: answerValue,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Select Answer',
                        border: OutlineInputBorder(),
                      ),
                      items: [
                        for (final o in options) DropdownMenuItem(value: o, child: Text(o)),
                      ],
                      onChanged: (v) { _answer = v ?? ''; _answerController.text = _answer; setState(() {}); },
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
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
