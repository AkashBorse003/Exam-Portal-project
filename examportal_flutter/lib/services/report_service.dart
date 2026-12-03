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

  /// Backend route: GET /api/reports/certificate/{resultId}.pdf
  Future<Uint8List> downloadMyCertificate(int resultId) async =>
      _api.downloadBytes('/api/reports/certificate/$resultId.pdf');

  /// Backend route: GET /analytics/quiz/{quizId}/ranking
  Future<List<dynamic>> getQuizRanking(int quizId) async {
    final response = await _api.get('/analytics/quiz/$quizId/ranking');
    if (response is! List) {
      throw ApiException('Unexpected ranking response format');
    }
    return response;
  }
}
