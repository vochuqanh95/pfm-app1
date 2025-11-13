import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/widgets/async_value_widget.dart';
import '../../common/models/models.dart';
import '../../common/providers/repository_providers.dart';

class BillsPage extends ConsumerStatefulWidget {
  const BillsPage({super.key});

  @override
  ConsumerState<BillsPage> createState() => _BillsPageState();
}

class _BillsPageState extends ConsumerState<BillsPage> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();
  DateTime? _dueDate;
  String? _recurringRuleId;

  @override
  void dispose() {
    _nameController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _createBill() async {
    final repository = ref.read(billRepositoryProvider);
    final name = _nameController.text.trim();
    final amount = double.tryParse(_amountController.text.trim());
    if (name.isEmpty || amount == null || _dueDate == null) {
      return;
    }
    await repository.create(
      name: name,
      amount: amount,
      dueDate: _dueDate!,
      recurringRuleId: _recurringRuleId,
    );
    if (!mounted) return;
    Navigator.of(context).pop();
    _nameController.clear();
    _amountController.clear();
    setState(() {
      _dueDate = null;
      _recurringRuleId = null;
    });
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
              Text('New bill', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 16),
              TextField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Name'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _amountController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(labelText: 'Amount'),
              ),
              const SizedBox(height: 12),
              ListTile(
                leading: const Icon(Icons.event),
                title: Text(
                  _dueDate == null
                      ? 'Select due date'
                      : DateFormat.yMMMd().format(_dueDate!),
                ),
                onTap: () async {
                  final now = DateTime.now();
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: now,
                    firstDate: DateTime(now.year - 1),
                    lastDate: DateTime(now.year + 2),
                  );
                  if (picked != null) {
                    setState(() => _dueDate = picked);
                  }
                },
              ),
              const SizedBox(height: 12),
              TextField(
                decoration: const InputDecoration(
                  labelText: 'Recurring rule ID (optional)',
                ),
                onChanged: (value) => _recurringRuleId = value.trim().isEmpty ? null : value.trim(),
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _createBill,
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
    final billsAsync = ref.watch(
      billStreamProvider((groupId: null, status: null)),
    );
    return Scaffold(
      appBar: AppBar(title: const Text('Bills')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openCreateDialog,
        icon: const Icon(Icons.add),
        label: const Text('Add bill'),
      ),
      body: AsyncValueWidget<List<Bill>>(
        value: billsAsync,
        data: (bills) {
          if (bills.isEmpty) {
            return const Center(child: Text('No bills to track.'));
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemBuilder: (context, index) {
              final bill = bills[index];
              return Card(
                child: ListTile(
                  leading: Icon(
                    bill.status == 'paid' ? Icons.check_circle : Icons.pending_actions,
                    color: bill.status == 'paid' ? Colors.green : Colors.orange,
                  ),
                  title: Text(bill.name),
                  subtitle: Text('${DateFormat.yMMMd().format(bill.dueDate)} • ${bill.status}'),
                  trailing: bill.status == 'paid'
                      ? null
                      : TextButton(
                          onPressed: () => ref.read(billRepositoryProvider).markPaid(bill.billId),
                          child: const Text('Mark paid'),
                        ),
                ),
              );
            },
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemCount: bills.length,
          );
        },
      ),
    );
  }
}
