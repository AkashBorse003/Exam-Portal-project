import 'question.dart';

class ExamSession {
  final int attemptId;
  final int quizId;
  final String quizTitle;
  final num maxMarks;
  final int secondsAllowed;
  final DateTime? startedAt;
  final DateTime? expiresAt;
  final List<Question> questions;

  const ExamSession({
    required this.attemptId,
    required this.quizId,
    required this.quizTitle,
    required this.maxMarks,
    required this.secondsAllowed,
    required this.questions,
    this.startedAt,
    this.expiresAt,
  });

  factory ExamSession.fromJson(Map<String, dynamic> json) => ExamSession(
        attemptId: (json['attemptId'] as num).toInt(),
        quizId: (json['quizId'] as num).toInt(),
        quizTitle: (json['quizTitle'] ?? '').toString(),
        maxMarks: (json['maxMarks'] as num?) ?? 0,
        secondsAllowed: (json['secondsAllowed'] as num?)?.toInt() ?? 0,
        startedAt: DateTime.tryParse((json['startedAt'] ?? '').toString()),
        expiresAt: DateTime.tryParse((json['expiresAt'] ?? '').toString()),
        questions: ((json['questions'] as List?) ?? [])
            .map((item) => Question.fromJson(item as Map<String, dynamic>))
            .toList(),
      );
}
