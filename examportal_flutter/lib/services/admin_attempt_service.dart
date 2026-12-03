import 'api_client.dart';
class AdminAttemptService {
  AdminAttemptService(this._api);
  final ApiClient _api;
  Future<List<Map<String,dynamic>>> getAttempts({String? status}) async {
    final suffix = status == null || status.isEmpty ? '' : '?status=$status';
    final data = await _api.get('/admin/exams/attempts$suffix');
    return (data as List).map((e)=>Map<String,dynamic>.from(e as Map)).toList();
  }
}
