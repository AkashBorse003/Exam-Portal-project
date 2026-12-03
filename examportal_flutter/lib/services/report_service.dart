import 'dart:typed_data';

import 'api_client.dart';

/// Authenticated report and certificate downloads. The UI decides where to save/share bytes.
class ReportService {
  ReportService(this._api);
  final ApiClient _api;

  Future<Uint8List> downloadAdminResultsXlsx() async =>
      _api.downloadBytes('/api/reports/results.xlsx');

  Future<Uint8List> downloadAdminResultsPdf() async =>
      _api.downloadBytes('/api/reports/results.pdf');

  Future<Uint8List> downloadMyCertificate(int resultId) async =>
      _api.downloadBytes('/api/reports/my/$resultId/certificate.pdf');

  Future<List<dynamic>> getQuizRanking(int quizId) async {
    final response = await _api.get('/api/reports/quiz/$quizId/ranking');
    return response as List<dynamic>;
  }
}
