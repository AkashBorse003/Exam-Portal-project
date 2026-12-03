import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../models/category.dart';
import '../../services/api_client.dart';
import '../../services/locator.dart';
import '../../widgets/dialogs.dart';

class ViewCategoriesPage extends StatefulWidget {
  const ViewCategoriesPage({super.key});

  @override
  State<ViewCategoriesPage> createState() => _ViewCategoriesPageState();
}

class _ViewCategoriesPageState extends State<ViewCategoriesPage> {
  List<Category> _categories = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final data = await categoryService.getCategories();
      if (mounted) setState(() => _categories = data);
    } on ApiException {
      if (mounted) {
        showAlert(context, title: 'Error !!', message: 'Error in loading data', kind: AlertKind.error);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(8),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text('All Categories', style: Theme.of(context).textTheme.titleLarge),
                ),
              ),
              const SizedBox(height: 8),
              for (final c in _categories)
                ListTile(
                  leading: const Icon(Icons.category),
                  title: Text(c.title),
                  subtitle: Text(c.description),
                ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => context.go('/admin/add-categories'),
                child: const Text('Add New Category'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
