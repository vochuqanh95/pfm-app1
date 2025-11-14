import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/widgets/async_value_widget.dart';
import '../../common/models/models.dart';
import '../../common/providers/repository_providers.dart';

class TransactionsPage extends ConsumerStatefulWidget {
  const TransactionsPage({super.key});

  @override
  ConsumerState<TransactionsPage> createState() => _TransactionsPageState();
}

class _TransactionsPageState extends ConsumerState<TransactionsPage> {
  DateTime _selectedMonth = DateTime.now();

  void _changeMonth(int delta) {
    setState(() {
      _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month + delta, 1);
    });
  }

  Future<void> _createTransaction(BuildContext context) async {
    final typeNotifier = ValueNotifier<String>('expense');
    final walletController = TextEditingController();
    final categoryController = TextEditingController();
    final amountController = TextEditingController();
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
          child: ListView(
            shrinkWrap: true,
            children: <Widget>[
              Text('Quick transaction', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 16),
              ValueListenableBuilder<String>(
                valueListenable: typeNotifier,
                builder: (context, type, _) {
                  return DropdownButtonFormField<String>(
                    value: type,
                    decoration: const InputDecoration(labelText: 'Type'),
                    items: const [
                      DropdownMenuItem(value: 'expense', child: Text('Expense')),
                      DropdownMenuItem(value: 'income', child: Text('Income')),
                      DropdownMenuItem(value: 'transfer', child: Text('Transfer')),
                    ],
                    onChanged: (value) => typeNotifier.value = value ?? 'expense',
                  );
                },
              ),
              const SizedBox(height: 12),
              TextField(
                controller: walletController,
                decoration: const InputDecoration(
                  labelText: 'Wallet ID',
                  helperText: 'Copy from wallets list',
                ),
              ),
              const SizedBox(height: 12),
              ValueListenableBuilder<String>(
                valueListenable: typeNotifier,
                builder: (context, type, _) {
                  if (type == 'transfer') {
                    return TextField(
                      controller: categoryController,
                      decoration: const InputDecoration(
                        labelText: 'Target wallet ID',
                        helperText: 'Destination wallet for transfer',
                      ),
                    );
                  }
                  return TextField(
                    controller: categoryController,
                    decoration: const InputDecoration(
                      labelText: 'Category ID',
                      helperText: 'Copy from categories list',
                    ),
                  );
                },
              ),
              const SizedBox(height: 12),
              TextField(
                controller: amountController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(labelText: 'Amount'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: noteController,
                decoration: const InputDecoration(labelText: 'Note (optional)'),
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: () async {
                  final type = typeNotifier.value;
                  final repository = ref.read(transactionRepositoryProvider);
                  final amount = double.tryParse(amountController.text.trim()) ?? 0;
                  try {
                    if (type == 'transfer') {
                      await repository.createTransfer(
                        fromWalletId: walletController.text.trim(),
                        toWalletId: categoryController.text.trim(),
                        amount: amount,
                        note: noteController.text.trim().isEmpty
                            ? null
                            : noteController.text.trim(),
                      );
                    } else if (type == 'income') {
                      await repository.createIncome(
                        categoryId: categoryController.text.trim(),
                        walletId: walletController.text.trim(),
                        amount: amount,
                        note: noteController.text.trim().isEmpty
                            ? null
                            : noteController.text.trim(),
                      );
                    } else {
                      await repository.createExpense(
                        categoryId: categoryController.text.trim(),
                        walletId: walletController.text.trim(),
                        amount: amount,
                        note: noteController.text.trim().isEmpty
                            ? null
                            : noteController.text.trim(),
                      );
                    }
                    if (context.mounted) {
                      Navigator.of(context).pop();
                    }
                  } catch (error) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Failed: $error')),
                      );
                    }
                  }
                },
                child: const Text('Save'),
              ),
            ],
          ),
        );
      },
    );
    typeNotifier.dispose();
    walletController.dispose();
    categoryController.dispose();
    amountController.dispose();
    noteController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final transactionsAsync = ref.watch(
      transactionsByMonthProvider((month: _selectedMonth, groupId: null)),
    );
    final formatter = DateFormat.yMMMM();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Transactions'),
        actions: [
          IconButton(
            onPressed: () => _changeMonth(-1),
            icon: const Icon(Icons.chevron_left),
            tooltip: 'Previous month',
          ),
          Center(child: Text(formatter.format(_selectedMonth))),
          IconButton(
            onPressed: () => _changeMonth(1),
            icon: const Icon(Icons.chevron_right),
            tooltip: 'Next month',
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _createTransaction(context),
        icon: const Icon(Icons.add),
        label: const Text('Add'),
      ),
      body: AsyncValueWidget<List<TransactionModel>>(
        value: transactionsAsync,
        data: (transactions) {
          if (transactions.isEmpty) {
            return const Center(child: Text('No transactions this month.'));
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: transactions.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final transaction = transactions[index];
              final amount = NumberFormat.simpleCurrency(name: transaction.currency)
                  .format(transaction.amount);
              final date = DateFormat.yMMMd().format(transaction.date);
              return Card(
                child: ListTile(
                  leading: Icon(
                    transaction.type == 'income'
                        ? Icons.arrow_downward
                        : transaction.type == 'expense'
                            ? Icons.arrow_upward
                            : Icons.compare_arrows,
                    color: transaction.type == 'income'
                        ? Colors.green
                        : transaction.type == 'expense'
                            ? Colors.red
                            : Colors.blue,
                  ),
                  title: Text(amount),
                  subtitle: Text('${transaction.type.toUpperCase()} • $date'),
                  trailing: Text(transaction.walletId),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
