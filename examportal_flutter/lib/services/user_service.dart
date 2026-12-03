import 'api_client.dart';

class UserService {
  UserService(this._api);
  final ApiClient _api;

  /// POST /user/  -> created user (has `id`)
  Future<Map<String, dynamic>> addUser(Map<String, dynamic> user) async =>
      (await _api.post('/user/', user)) as Map<String, dynamic>;
}

  Future<List<Map<String,dynamic>>> getManagedUsers() async =>
      ((await _api.get('/admin/access/users')) as List).map((e)=>Map<String,dynamic>.from(e as Map)).toList();
  Future<List<Map<String,dynamic>>> getRoles() async =>
      ((await _api.get('/admin/access/roles')) as List).map((e)=>Map<String,dynamic>.from(e as Map)).toList();
  Future<void> assignRoles(int userId,List<int> roleIds) async {
    await _api.put('/admin/access/users/$userId/roles',{'roleIds':roleIds});
  }
  Future<void> deleteManagedUser(int userId) async { await _api.delete('/user/$userId'); }
