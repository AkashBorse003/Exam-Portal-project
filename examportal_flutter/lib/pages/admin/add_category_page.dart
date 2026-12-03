import 'package:flutter/material.dart';

import '../../models/category.dart';
import '../../services/api_client.dart';
import '../../services/locator.dart';
import '../../widgets/dialogs.dart';
import '../../widgets/responsive.dart';

class AddCategoryPage extends StatefulWidget {
  const AddCategoryPage({super.key});

  @override
  State<AddCategoryPage> createState() => _AddCategoryPageState();
}

class _AddCategoryPageState extends State<AddCategoryPage> {
  final _title = TextEditingController();
  final _description = TextEditingController();

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_title.text.trim().isEmpty) {
      showSnack(context, 'Title Required!!', seconds: 2);
      return;
    }
    try {
      await categoryService
          .addCategory(Category(title: _title.text.trim(), description: _description.text.trim()));
      if (!mounted) return;
      _title.clear();
      _description.clear();
      showAlert(context, title: 'Success !! Category Added Successfully', kind: AlertKind.success);
    } on ApiException {
      if (mounted) showAlert(context, title: 'Error !!', message: 'server error!!', kind: AlertKind.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(8),
      child: Constrained(
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Add New Category', style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 20),
                TextField(
                  controller: _title,
                  decoration: const InputDecoration(
                    labelText: 'Title',
                    hintText: 'Enter here',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _description,
                  minLines: 6,
                  maxLines: 6,
                  decoration: const InputDecoration(
                    labelText: 'Description',
                    hintText: 'Enter Description',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 20),
                Center(child: FilledButton(onPressed: _submit, child: const Text('Add'))),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
