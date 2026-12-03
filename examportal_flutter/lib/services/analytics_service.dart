import 'api_client.dart';

class AnalyticsService {
  AnalyticsService(this._api);
  final ApiClient _api;
  Future<Map<String, dynamic>> getAdminOverview() async =>
      Map<String, dynamic>.from(await _api.get('/analytics/admin/overview') as Map);
}
