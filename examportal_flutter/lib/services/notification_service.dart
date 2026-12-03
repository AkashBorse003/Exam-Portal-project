import 'api_client.dart';
class NotificationService {
  NotificationService(this._api);
  final ApiClient _api;
  Future<List<Map<String,dynamic>>> getMine() async => ((await _api.get('/api/notifications')) as List).map((e)=>Map<String,dynamic>.from(e as Map)).toList();
  Future<void> markRead(int id) async { await _api.put('/api/notifications/$id/read'); }
  Future<void> markAllRead() async { await _api.put('/api/notifications/read-all'); }
  Future<dynamic> broadcast(String message,{String? username,String type='INFO'}) => _api.post('/api/notifications/broadcast',{'message':message,'username':username,'type':type});
}