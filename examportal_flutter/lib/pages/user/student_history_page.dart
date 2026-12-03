import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:file_saver/file_saver.dart';
import '../../models/quiz_result.dart';
import '../../services/locator.dart';

class StudentHistoryPage extends StatefulWidget {
  const StudentHistoryPage({super.key});
  @override
  State<StudentHistoryPage> createState() => _StudentHistoryPageState();
}

class _StudentHistoryPageState extends State<StudentHistoryPage> {
  List<QuizResult> rows = [];
  bool loading = true;
  String? error;

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    setState(() {
      loading = true;
      error = null;
    });
    try {
      final data = await resultService.getMyResults();
      final list = (data as List)
          .map((e) => QuizResult.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
      if (mounted) setState(() => rows = list);
    } catch (e) {
      if (mounted) setState(() => error = e.toString());
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> downloadCertificate(QuizResult result) async {
    if (result.resultId == null || !result.passed) return;
    try {
      final bytes = await reportService.downloadMyCertificate(result.resultId!);
      await FileSaver.instance.saveFile(
        name: 'exam-certificate-${result.resultId}',
        bytes: bytes,
        ext: 'pdf',
        mimeType: MimeType.pdf,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Certificate prepared.')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Certificate download failed: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    Widget content;
    if (loading) {
      content = const Center(child: CircularProgressIndicator());
    } else if (error != null) {
      content = Center(child: Text(error!));
    } else if (rows.isEmpty) {
      content = const Center(child: Text('No exam attempts yet.'));
    } else {
      content = RefreshIndicator(
        onRefresh: load,
        child: ListView.builder(
          itemCount: rows.length,
          itemBuilder: (context, index) {
            final result = rows[index];
            return Card(
              child: ListTile(
                leading: CircleAvatar(
                  child: Text('${result.percentage.toStringAsFixed(0)}%'),
                ),
                title: Text(result.quizTitle),
                subtitle: Text('Marks: ${result.marks} / ${result.maxMarks}'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      result.pendingGrading
                          ? Icons.pending_actions
                          : (result.passed ? Icons.check_circle : Icons.info_outline),
                      color: result.pendingGrading
                          ? Colors.orange
                          : (result.passed ? Colors.green : Colors.orange),
                    ),
                    if (result.passed)
                      IconButton(
                        tooltip: 'Download certificate',
                        onPressed: () => downloadCertificate(result),
                        icon: const Icon(Icons.workspace_premium),
                      ),
                  ],
                ),
                onTap: () => context.push('/result', extra: result),
              ),
            );
          },
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Exam History')),
      body: content,
    );
  }
}
