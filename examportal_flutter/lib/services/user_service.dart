import 'api_client.dart';

class UserService {
  UserService(this._api);
  final ApiClient _api;

  /// POST /user/  -> created user (has `id`)
  Future<Map<String, dynamic>> addUser(Map<String, dynamic> user) async =>
      (await _api.post('/user/', user)) as Map<String, dynamic>;
}
