import '../models/quiz.dart';
import 'api_client.dart';

class QuizService {
  QuizService(this._api);
  final ApiClient _api;

  List<Quiz> _list(dynamic data) =>
      (data as List).map((e) => Quiz.fromJson(e as Map<String, dynamic>)).toList();

  Future<List<Quiz>> quizzes() async => _list(await _api.get('/quiz/'));

  Future<void> addQuiz(Quiz q) => _api.post('/quiz/', q.toJson());

  Future<void> deleteQuiz(int qid) => _api.delete('/quiz/$qid');

  Future<Quiz> getSingleQuiz(int qid) async =>
      Quiz.fromJson(await _api.get('/quiz/$qid') as Map<String, dynamic>);

  Future<void> updateQuiz(Quiz q) => _api.put('/quiz/', q.toJson());

  Future<List<Quiz>> getQuizzesOfCategory(int cid) async =>
      _list(await _api.get('/quiz/category/$cid'));

  Future<List<Quiz>> getActiveQuizzes() async => _list(await _api.get('/quiz/active/'));

  Future<List<Quiz>> getActiveQuizzesOfCategory(int cid) async =>
      _list(await _api.get('/quiz/category/active/$cid'));
}
