import 'api_client.dart';
class GradingService {
  GradingService(this._api);
  final ApiClient _api;
  Future<List<Map<String,dynamic>>> getPending() async => ((await _api.get('/admin/grading/pending')) as List).map((e)=>Map<String,dynamic>.from(e as Map)).toList();
  Future<dynamic> grade(int id,double marks,String feedback)=>_api.put('/admin/grading/answers/$id',{'awardedMarks':marks,'feedback':feedback});
}