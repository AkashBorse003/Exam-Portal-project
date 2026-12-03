import 'package:flutter/material.dart';
import '../../services/locator.dart';

class UserManagementPage extends StatefulWidget {
  const UserManagementPage({super.key});
  @override
  State<UserManagementPage> createState() => _UserManagementPageState();
}

class _UserManagementPageState extends State<UserManagementPage> {
  List<Map<String, dynamic>> users = [];
  List<Map<String, dynamic>> roles = [];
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
      final loadedUsers = await userService.getManagedUsers();
      final loadedRoles = await userService.getRoles();
      if (mounted) {
        setState(() {
          users = loadedUsers;
          roles = loadedRoles;
        });
      }
    } catch (e) {
      if (mounted) setState(() => error = e.toString());
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> editRoles(Map<String, dynamic> user) async {
    final current = (user['roleIds'] as List? ?? [])
        .map((value) => (value as num).toInt())
        .toSet();
    final selected = <int>{...current};
    final updated = await showDialog<Set<int>>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          title: Text('Roles: ${user['username']}'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final role in roles)
                  CheckboxListTile(
                    value: selected.contains((role['id'] as num).toInt()),
                    title: Text((role['name'] ?? '').toString()),
                    onChanged: (value) {
                      final id = (role['id'] as num).toInt();
                      setDialogState(() {
                        if (value == true) {
                          selected.add(id);
                        } else {
                          selected.remove(id);
                        }
                      });
                    },
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, selected),
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
    if (updated == null) return;
    if (updated.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('At least one role is required')),
        );
      }
      return;
    }
    try {
      await userService.assignRoles(
        (user['id'] as num).toInt(),
        updated.toList(),
      );
      await load();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
  }

  Future<void> deleteUser(Map<String, dynamic> user) async {
    final accepted = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete user?'),
        content: Text('Delete ${user['username']}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (accepted != true) return;
    try {
      await userService.deleteManagedUser((user['id'] as num).toInt());
      await load();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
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
    } else if (users.isEmpty) {
      content = const Center(child: Text('No users found.'));
    } else {
      content = ListView.builder(
        itemCount: users.length,
        itemBuilder: (context, index) {
          final user = users[index];
          final fullName = '${user['firstname'] ?? ''} ${user['lastname'] ?? ''}'.trim();
          final rolesText = (user['roleNames'] as List? ?? []).join(', ');
          final username = (user['username'] ?? '').toString();
          return Card(
            child: ListTile(
              leading: CircleAvatar(
                child: Text(username.isEmpty ? '?' : username[0].toUpperCase()),
              ),
              title: Text(fullName.isEmpty ? username : fullName),
              subtitle: Text('${user['email'] ?? ''}\nRoles: $rolesText'),
              isThreeLine: true,
              trailing: PopupMenuButton<String>(
                onSelected: (value) {
                  if (value == 'roles') editRoles(user);
                  if (value == 'delete') deleteUser(user);
                },
                itemBuilder: (context) => const [
                  PopupMenuItem(value: 'roles', child: Text('Manage roles')),
                  PopupMenuItem(value: 'delete', child: Text('Delete user')),
                ],
              ),
            ),
          );
        },
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('User Management'),
        actions: [IconButton(onPressed: load, icon: const Icon(Icons.refresh))],
      ),
      body: content,
    );
  }
}
