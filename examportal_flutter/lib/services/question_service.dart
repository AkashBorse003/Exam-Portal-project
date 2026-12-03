import '../models/question.dart';
import 'api_client.dart';

class QuestionService {
  QuestionService(this._api);
  final ApiClient _api;

  List<Question> _list(dynamic data) =>
      (data as List).map((e) => Question.fromJson(e as Map<String, dynamic>)).toList();

  /// Admin view: all questions of a quiz (includes the correct answer).
  Future<List<Question>> getQuestionsOfQuiz(int qid) async =>
      _list(await _api.get('/question/quiz/all/$qid'));

  /// User view: questions used for attempting the quiz.
  Future<List<Question>> getQuestionsOfQuizForTest(int qid) async =>
      _list(await _api.get('/question/quiz/$qid'));

  Future<void> addQuestion(Question q) => _api.post('/question/', q.toJson());

  Future<void> deleteQuestion(int quesid) => _api.delete('/question/$quesid');

  Future<Question> getSingleQuestion(int quesid) async =>
      Question.fromJson(await _api.get('/question/$quesid') as Map<String, dynamic>);

  Future<void> updateQuestion(Question q) => _api.put('/question/', q.toJson());
}
