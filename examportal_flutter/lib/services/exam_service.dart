import '../models/exam_session.dart';
import '../models/question.dart';
import '../models/quiz_result.dart';
import 'api_client.dart';

class ExamService {
  ExamService(this._api);
  final ApiClient _api;

  Future<ExamSession> startExam(int quizId) async {
    final data = await _api.post('/exam/start/$quizId', <String, dynamic>{});
    return ExamSession.fromJson(data as Map<String, dynamic>);
  }

  Future<Map<String, dynamic>> resumeExam(int quizId) async {
    final data = await _api.get('/exam/resume/$quizId');
    return Map<String, dynamic>.from(data as Map);
  }

  Future<void> saveProgress(int attemptId, List<Question> questions) async {
    final answers = <String, String>{};
    for (final question in questions) {
      if (question.quesid != null) answers['${question.quesid}'] = question.givenAnswer;
    }
    await _api.put('/exam/progress/$attemptId', {'answers': answers});
  }

  Future<QuizResult> submitExam(int attemptId, List<Question> questions) async {
    final answers = questions
        .where((question) => question.quesid != null)
        .map((question) => <String, dynamic>{
              'questionId': question.quesid,
              'selectedAnswer': question.givenAnswer,
            })
        .toList();
    final data = await _api.post('/exam/submit/$attemptId', {'answers': answers});
    return QuizResult.fromJson(data as Map<String, dynamic>);
  }
}
