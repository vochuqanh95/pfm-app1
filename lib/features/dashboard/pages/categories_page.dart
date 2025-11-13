import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/async_value_widget.dart';
import '../../common/models/models.dart';
import '../../common/providers/repository_providers.dart';

class CategoriesPage extends ConsumerStatefulWidget {
  const CategoriesPage({super.key});

  @override
  ConsumerState<CategoriesPage> createState() => _CategoriesPageState();
}

class _CategoriesPageState extends ConsumerState<CategoriesPage> {
  final TextEditingController _nameController = TextEditingController();
  String _type = 'expense';

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _createCategory() async {
    final repository = ref.read(categoryRepositoryProvider);
    final name = _nameController.text.trim();
    if (name.isEmpty) return;
    await repository.create(name: name, type: _type);
    if (!mounted) return;
    Navigator.of(context).pop();
    _nameController.clear();
    setState(() => _type = 'expense');
  }

  void _openCreateDialog() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text('New category', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 16),
              TextField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Name'),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _type,
                items: const [
                  DropdownMenuItem(value: 'expense', child: Text('Expense')),
                  DropdownMenuItem(value: 'income', child: Text('Income')),
                ],
                onChanged: (value) => setState(() => _type = value ?? 'expense'),
                decoration: const InputDecoration(labelText: 'Type'),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _createCategory,
                  child: const Text('Save'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final categoriesAsync = ref.watch(
      categoryStreamProvider((groupId: null, type: null)),
    );
    return Scaffold(
      appBar: AppBar(title: const Text('Categories')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openCreateDialog,
        icon: const Icon(Icons.add),
        label: const Text('Add'),
      ),
      body: AsyncValueWidget<List<Category>>(
        value: categoriesAsync,
        data: (categories) {
          if (categories.isEmpty) {
            return const Center(child: Text('Create a category to get started.'));
          }
          final income = categories.where((c) => c.type == 'income').toList();
          final expense = categories.where((c) => c.type == 'expense').toList();
          return ListView(
            padding: const EdgeInsets.all(16),
            children: <Widget>[
              if (income.isNotEmpty) ...<Widget>[
                Text('Income', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                ...income.map((category) => Card(
                      child: ListTile(
                        leading: const Icon(Icons.trending_up),
                        title: Text(category.name),
                        subtitle:
                            category.isSystem ? const Text('System default') : null,
                      ),
                    )),
                const SizedBox(height: 24),
              ],
              Text('Expense', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              ...expense.map((category) => Card(
                    child: ListTile(
                      leading: const Icon(Icons.trending_down),
                      title: Text(category.name),
                      subtitle:
                          category.isSystem ? const Text('System default') : null,
                    ),
                  )),
            ],
          );
        },
      ),
    );
  }
}
