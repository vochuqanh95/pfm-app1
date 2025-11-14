import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/widgets/async_value_widget.dart';
import '../../common/models/models.dart';
import '../../common/providers/repository_providers.dart';

class BudgetsPage extends ConsumerStatefulWidget {
  const BudgetsPage({super.key});

  @override
  ConsumerState<BudgetsPage> createState() => _BudgetsPageState();
}

class _BudgetsPageState extends ConsumerState<BudgetsPage> {
  final TextEditingController _categoryController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();
  DateTimeRange? _range;

  @override
  void dispose() {
    _categoryController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _createBudget() async {
    final repository = ref.read(budgetRepositoryProvider);
    final categoryId = _categoryController.text.trim();
    final amount = double.tryParse(_amountController.text.trim());
    final range = _range;
    if (categoryId.isEmpty || amount == null || range == null) {
      return;
    }
    await repository.create(
      categoryId: categoryId,
      amount: amount,
      startDate: range.start,
      endDate: range.end,
    );
    if (!mounted) return;
    Navigator.of(context).pop();
    _categoryController.clear();
    _amountController.clear();
    setState(() => _range = null);
  }

  void _openCreateDialog() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            left: 24,
            right: 24,
            top: 24,
            bottom: MediaQuery.of(context).viewInsets.bottom + 24,
          ),
          child: ListView(
            shrinkWrap: true,
            children: <Widget>[
              Text('New budget', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 16),
              TextField(
                controller: _categoryController,
                decoration: const InputDecoration(labelText: 'Category ID'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _amountController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(labelText: 'Amount'),
              ),
              const SizedBox(height: 12),
              ListTile(
                leading: const Icon(Icons.date_range),
                title: Text(
                  _range == null
                      ? 'Select date range'
                      : '${DateFormat.yMMMd().format(_range!.start)} – ${DateFormat.yMMMd().format(_range!.end)}',
                ),
                onTap: () async {
                  final now = DateTime.now();
                  final picked = await showDateRangePicker(
                    context: context,
                    firstDate: DateTime(now.year - 1),
                    lastDate: DateTime(now.year + 3),
                  );
                  if (picked != null) {
                    setState(() => _range = picked);
                  }
                },
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _createBudget,
                child: const Text('Save'),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final budgetsAsync = ref.watch(budgetStreamProvider(null));
    return Scaffold(
      appBar: AppBar(title: const Text('Budgets')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openCreateDialog,
        icon: const Icon(Icons.add),
        label: const Text('Add'),
      ),
      body: AsyncValueWidget<List<Budget>>(
        value: budgetsAsync,
        data: (budgets) {
          if (budgets.isEmpty) {
            return const Center(child: Text('No budgets yet.'));
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: budgets.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final budget = budgets[index];
              final usageAsync = ref.watch(budgetUsageProvider(budget));
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text('Category: ${budget.categoryId}',
                          style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 8),
                      Text(
                        'Period: ${DateFormat.yMMMd().format(budget.startDate)} - ${DateFormat.yMMMd().format(budget.endDate)}',
                      ),
                      const SizedBox(height: 12),
                      AsyncValueWidget<BudgetUsage>(
                        value: usageAsync,
                        data: (usage) {
                          final percentage = (usage.percentUsed * 100).clamp(0, 999).toStringAsFixed(1);
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              LinearProgressIndicator(
                                value: usage.budget.amount == 0
                                    ? 0
                                    : (usage.spent / usage.budget.amount).clamp(0, 1),
                              ),
                              const SizedBox(height: 8),
                              Text('Spent ${usage.spent.toStringAsFixed(2)} / '
                                  '${usage.budget.amount.toStringAsFixed(2)} ($percentage%)'),
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
