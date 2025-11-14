import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/widgets/async_value_widget.dart';
import '../../common/models/models.dart';
import '../../common/providers/repository_providers.dart';

class GoalsPage extends ConsumerWidget {
  const GoalsPage({super.key});

  Future<void> _createGoal(BuildContext context, WidgetRef ref) async {
    final nameController = TextEditingController();
    final targetController = TextEditingController();
    DateTime? deadline;
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 24,
                right: 24,
                top: 24,
                bottom: MediaQuery.of(context).viewInsets.bottom + 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text('New goal', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 16),
                  TextField(
                    controller: nameController,
                    decoration: const InputDecoration(labelText: 'Name'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: targetController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(labelText: 'Target amount'),
                  ),
                  const SizedBox(height: 12),
                  ListTile(
                    leading: const Icon(Icons.event),
                    title: Text(
                      deadline == null
                          ? 'Select deadline'
                          : DateFormat.yMMMd().format(deadline!),
                    ),
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        firstDate: DateTime.now(),
                        lastDate: DateTime(DateTime.now().year + 5),
                        initialDate: DateTime.now().add(const Duration(days: 30)),
                      );
                      if (picked != null) {
                        setState(() => deadline = picked);
                      }
                    },
                  ),
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: () async {
                      final repository = ref.read(goalRepositoryProvider);
                      final name = nameController.text.trim();
                      final target = double.tryParse(targetController.text.trim());
                      if (name.isEmpty || target == null) {
                        return;
                      }
                      await repository.create(
                        name: name,
                        targetAmount: target,
                        deadline: deadline,
                      );
                      if (context.mounted) {
                        Navigator.of(context).pop();
                      }
                    },
                    child: const Text('Save'),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
    nameController.dispose();
    targetController.dispose();
  }

  Future<void> _addContribution(
    BuildContext context,
    WidgetRef ref,
    Goal goal,
  ) async {
    final amountController = TextEditingController();
    final walletController = TextEditingController();
    final noteController = TextEditingController();
    await showModalBottomSheet<void>(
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
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text('Contribution', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 16),
              TextField(
                controller: amountController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(labelText: 'Amount'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: walletController,
                decoration: const InputDecoration(labelText: 'Wallet ID'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: noteController,
                decoration: const InputDecoration(labelText: 'Note (optional)'),
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: () async {
                  final amount = double.tryParse(amountController.text.trim());
                  if (amount == null) return;
                  await ref.read(goalContributionRepositoryProvider).contribute(
                        goalId: goal.goalId,
                        walletId: walletController.text.trim(),
                        amount: amount,
                        note: noteController.text.trim().isEmpty
                            ? null
                            : noteController.text.trim(),
                      );
                  if (context.mounted) {
                    Navigator.of(context).pop();
                  }
                },
                child: const Text('Save'),
              ),
            ],
          ),
        );
      },
    );
    amountController.dispose();
    walletController.dispose();
    noteController.dispose();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final goalsAsync = ref.watch(goalStreamProvider(null));
    return Scaffold(
      appBar: AppBar(title: const Text('Goals')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _createGoal(context, ref),
        icon: const Icon(Icons.add),
        label: const Text('Add goal'),
      ),
      body: AsyncValueWidget<List<Goal>>(
        value: goalsAsync,
        data: (goals) {
          if (goals.isEmpty) {
            return const Center(child: Text('No savings goals yet.'));
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemBuilder: (context, index) {
              final goal = goals[index];
              final percent = goal.targetAmount == 0
                  ? 0.0
                  : (goal.savedAmount / goal.targetAmount).clamp(0, 1);
              final contributionsAsync = ref.watch(goalContributionStreamProvider(goal.goalId));
              return Card(
                child: ExpansionTile(
                  title: Text(goal.name),
                  subtitle: Text('Deadline: ${DateFormat.yMMMd().format(goal.deadline)}'),
                  children: <Widget>[
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          LinearProgressIndicator(value: percent),
                          const SizedBox(height: 8),
                          Text('Saved ${goal.savedAmount.toStringAsFixed(2)} / '
                              '${goal.targetAmount.toStringAsFixed(2)}'),
                          const SizedBox(height: 12),
                          AsyncValueWidget<List<GoalContribution>>(
                            value: contributionsAsync,
                            data: (items) {
                              if (items.isEmpty) {
                                return const Text('No contributions yet.');
                              }
                              return Column(
                                children: items
                                    .map(
                                      (item) => ListTile(
                                        leading: const Icon(Icons.savings),
                                        title: Text('+${item.amount.toStringAsFixed(2)}'),
                                        subtitle: Text(DateFormat.yMMMd()
                                            .add_Hm()
                                            .format(item.contributedAt)),
                                      ),
                                    )
                                    .toList(),
                              );
                            },
                          ),
                          const SizedBox(height: 8),
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton.icon(
                              onPressed: () => _addContribution(context, ref, goal),
                              icon: const Icon(Icons.add),
                              label: const Text('Add contribution'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemCount: goals.length,
          );
        },
      ),
    );
  }
}
