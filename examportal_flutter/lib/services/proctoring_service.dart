import 'api_client.dart';
class ProctoringService {
  ProctoringService(this._api);
  final ApiClient _api;
  Future<List<Map<String,dynamic>>> getEvents() async => ((await _api.get('/api/proctoring/events')) as List).map((e)=>Map<String,dynamic>.from(e as Map)).toList();
  Future<void> record(int attemptId,String eventType,{String? details}) async { await _api.post('/api/proctoring/attempts/$attemptId/events',{'eventType':eventType,'details':details}); }
}