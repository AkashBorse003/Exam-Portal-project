import 'api_client.dart';

/// Port of ResultService. The Angular result screen was never finished, so
/// these are provided for when you wire it up.
class ResultService {
  ResultService(this._api);
  final ApiClient _api;
  static const _base = '/result';

  Future<dynamic> getMyResults() => _api.get('$_base/my');
  Future<dynamic> getMyReview(int resultId) => _api.get('$_base/my/$resultId/review');
  Future<dynamic> getResultById(int resultId) => _api.get('$_base/$resultId');
  Future<dynamic> getAllResults() => _api.get('$_base/all');
  Future<dynamic> getResultsByUserId(int userId) => _api.get('$_base/user/$userId');
  Future<dynamic> addResultByUserId(int userId, Map<String, dynamic> result) =>
      _api.post('$_base/user/add/$userId', result);
  Future<dynamic> updateResultByUserId(
          int userId, int resultId, Map<String, dynamic> newResult) =>
      _api.put('$_base/user/$userId/result/$resultId', newResult);
  Future<dynamic> deleteResultsByUserId(int userId) => _api.delete('$_base/user/$userId');
}
