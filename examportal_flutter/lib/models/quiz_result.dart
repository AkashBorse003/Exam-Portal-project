/// Server-calculated, persisted result for a completed exam attempt.
class QuizResult {
  final int? resultId;
  final int? quizId;
  final String quizTitle;
  final num marks;
  final num maxMarks;
  final int correctAnswers;
  final int incorrectAnswers;
  final int attempted;
  final int totalQuestions;
  final num percentage;
  final DateTime? submittedAt;
  final bool passed;
  final bool reviewAllowed;
  final bool pendingGrading;

  const QuizResult({
    this.resultId,
    this.quizId,
    required this.quizTitle,
    required this.marks,
    this.maxMarks = 0,
    required this.correctAnswers,
    this.incorrectAnswers = 0,
    required this.attempted,
    required this.totalQuestions,
    this.percentage = 0,
    this.submittedAt,
    this.passed = false,
    this.reviewAllowed = true,
    this.pendingGrading = false,
  });

  factory QuizResult.fromJson(Map<String, dynamic> json) => QuizResult(
        resultId: (json['resultId'] as num?)?.toInt(),
        quizId: (json['quizId'] as num?)?.toInt(),
        quizTitle: (json['quizTitle'] ?? '').toString(),
        marks: (json['marks'] as num?) ?? 0,
        maxMarks: (json['maxMarks'] as num?) ?? 0,
        correctAnswers: (json['correctAnswers'] as num?)?.toInt() ?? 0,
        incorrectAnswers: (json['incorrectAnswers'] as num?)?.toInt() ?? 0,
        attempted: (json['attempted'] as num?)?.toInt() ?? 0,
        totalQuestions: (json['totalQuestions'] as num?)?.toInt() ?? 0,
        percentage: (json['percentage'] as num?) ?? 0,
        submittedAt: DateTime.tryParse((json['submittedAt'] ?? '').toString()),
        passed: json['passed'] == true,
        reviewAllowed: json['reviewAllowed'] != false,
        pendingGrading: json['pendingGrading'] == true,
      );
}
