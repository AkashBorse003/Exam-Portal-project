import 'package:flutter/material.dart';

import '../services/locator.dart';
import '../widgets/dialogs.dart';
import '../widgets/responsive.dart';

/// Shown inside the admin dashboard (route /admin/profile).
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = authService.user;
    if (user == null) return const SizedBox.shrink();

    TableRow row(String k, String v) => TableRow(children: [
          Padding(padding: const EdgeInsets.all(12), child: Text(k)),
          Padding(padding: const EdgeInsets.all(12), child: Text(v)),
        ]);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(8),
      child: Constrained(
        maxWidth: 700,
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Text('Your Profile Details', style: Theme.of(context).textTheme.headlineSmall),
                const SizedBox(height: 16),
                const CircleAvatar(radius: 60, child: Icon(Icons.person, size: 64)),
                const SizedBox(height: 12),
                Text(user.fullName, style: Theme.of(context).textTheme.headlineMedium),
                const SizedBox(height: 16),
                Table(
                  border: TableBorder(
                    horizontalInside: BorderSide(color: Colors.grey.shade300),
                    top: BorderSide(color: Colors.grey.shade300),
                    bottom: BorderSide(color: Colors.grey.shade300),
                  ),
                  columnWidths: const {0: FlexColumnWidth(1), 1: FlexColumnWidth(2)},
                  children: [
                    row('Username', user.username),
                    row('Userid', 'Exam-${user.id}'),
                    if (user.phone.isNotEmpty) row('Phone', user.phone),
                    row('Role', user.authorities.isNotEmpty ? user.authorities.first : ''),
                    row('Status', user.enabled ? 'ACTIVE' : 'NONACTIVE'),
                  ],
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 12,
                  children: [
                    FilledButton(
                      onPressed: () => showSnack(context, 'Update is not implemented yet'),
                      child: const Text('UPDATE'),
                    ),
                    FilledButton(
                      style: FilledButton.styleFrom(backgroundColor: const Color(0xFFFF4081)),
                      onPressed: () => showSnack(context, 'Share is not implemented yet'),
                      child: const Text('SHARE'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
