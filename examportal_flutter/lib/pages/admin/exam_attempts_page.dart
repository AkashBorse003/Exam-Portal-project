import 'package:flutter/material.dart';
import '../../services/locator.dart';

class ExamAttemptsPage extends StatefulWidget {
  const ExamAttemptsPage({super.key});
  @override
  State<ExamAttemptsPage> createState() => _ExamAttemptsPageState();
}

class _ExamAttemptsPageState extends State<ExamAttemptsPage> {
  List<Map<String, dynamic>> rows = [];
  bool loading = true;
  String? error;
  String filter = 'ALL';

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
      final data = await adminAttemptService.getAttempts(
        status: filter == 'ALL' ? null : filter,
      );
      if (mounted) setState(() => rows = data);
    } catch (e) {
      if (mounted) setState(() => error = e.toString());
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Widget _body() {
    if (loading) return const Center(child: CircularProgressIndicator());
    if (error != null) return Center(child: Text(error!));
    if (rows.isEmpty) return const Center(child: Text('No attempts found.'));
    return ListView.builder(
      itemCount: rows.length,
      itemBuilder: (context, index) {
        final attempt = rows[index];
        return Card(
          child: ListTile(
            leading: const Icon(Icons.assignment),
            title: Text((attempt['quizTitle'] ?? 'Exam').toString()),
            subtitle: Text(
              'Student: ${attempt['username'] ?? ''}\n'
              'Status: ${attempt['status'] ?? ''}\n'
              'Started: ${attempt['startedAt'] ?? ''}\n'
              'Submitted: ${attempt['submittedAt'] ?? '-'}',
            ),
            isThreeLine: true,
            trailing: Text((attempt['status'] ?? '').toString()),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Exam Attempts'),
        actions: [IconButton(onPressed: load, icon: const Icon(Icons.refresh))],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: DropdownButtonFormField<String>(
              value: filter,
              decoration: const InputDecoration(
                labelText: 'Filter status',
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(value: 'ALL', child: Text('All attempts')),
                DropdownMenuItem(value: 'IN_PROGRESS', child: Text('In progress')),
                DropdownMenuItem(value: 'SUBMITTED', child: Text('Submitted')),
                DropdownMenuItem(value: 'EXPIRED', child: Text('Expired')),
              ],
              onChanged: (value) {
                if (value != null) {
                  setState(() => filter = value);
                  load();
                }
              },
            ),
          ),
          Expanded(child: _body()),
        ],
      ),
    );
  }
}
