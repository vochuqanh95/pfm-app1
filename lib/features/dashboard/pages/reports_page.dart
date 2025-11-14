import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/widgets/async_value_widget.dart';
import '../../common/models/models.dart';
import '../../common/providers/repository_providers.dart';

class ReportsPage extends ConsumerStatefulWidget {
  const ReportsPage({super.key});

  @override
  ConsumerState<ReportsPage> createState() => _ReportsPageState();
}

class _ReportsPageState extends ConsumerState<ReportsPage> {
  DateTimeRange _range = DateTimeRange(
    start: DateTime(DateTime.now().year, DateTime.now().month, 1),
    end: DateTime(DateTime.now().year, DateTime.now().month + 1, 0),
  );

  void _pickRange() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(DateTime.now().year - 1),
      lastDate: DateTime(DateTime.now().year + 1),
      initialDateRange: _range,
    );
    if (picked != null) {
      setState(() => _range = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final filter = TransactionFilter(
      startDate: _range.start,
      endDate: _range.end,
    );
    final transactionsAsync = ref.watch(transactionFilterProvider(filter));
    return Scaffold(
      appBar: AppBar(
        title: const Text('Reports'),
        actions: [
          IconButton(
            onPressed: _pickRange,
            icon: const Icon(Icons.filter_list),
          ),
        ],
      ),
      body: AsyncValueWidget<List<TransactionModel>>(
        value: transactionsAsync,
        data: (transactions) {
          if (transactions.isEmpty) {
            return const Center(child: Text('No data for this period.'));
          }
          final income = transactions
              .where((tx) => tx.type == 'income')
              .fold<double>(0, (sum, tx) => sum + tx.amount);
          final expense = transactions
              .where((tx) => tx.type == 'expense')
              .fold<double>(0, (sum, tx) => sum + tx.amount);
          final net = income - expense;

          final groupedByCategory = <String, double>{};
          for (final tx in transactions.where((tx) => tx.type == 'expense')) {
            groupedByCategory.update(tx.categoryId, (value) => value + tx.amount,
                ifAbsent: () => tx.amount);
          }

          final highestCategory = groupedByCategory.entries
              .toList()
              ..sort((a, b) => b.value.compareTo(a.value));

          return ListView(
            padding: const EdgeInsets.all(16),
            children: <Widget>[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text('Overview', style: Theme.of(context).textTheme.titleLarge),
                      const SizedBox(height: 12),
                      _ReportStat(label: 'Income', value: income, color: Colors.green),
                      _ReportStat(label: 'Expense', value: expense, color: Colors.red),
                      _ReportStat(label: 'Net', value: net,
                          color: net >= 0 ? Colors.blue : Colors.orange),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text('Top categories',
                          style: Theme.of(context).textTheme.titleLarge),
                      const SizedBox(height: 12),
                      if (highestCategory.isEmpty)
                        const Text('No expense categories yet.')
                      else
                        ...highestCategory.take(5).map((entry) {
                          final percent = expense == 0
                              ? 0
                              : (entry.value / expense * 100).clamp(0, 100);
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Row(
                              children: <Widget>[
                                Expanded(child: Text(entry.key)),
                                Text('${entry.value.toStringAsFixed(2)} (${percent.toStringAsFixed(1)}%)'),
                              ],
                            ),
                          );
                        }),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text('Cashflow trend',
                          style: Theme.of(context).textTheme.titleLarge),
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 200,
                        child: CustomPaint(
                          painter: _LineChartPainter(transactions: transactions),
                          child: const SizedBox.expand(),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ReportStat extends StatelessWidget {
  const _ReportStat({required this.label, required this.value, required this.color});

  final String label;
  final double value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Text(label, style: Theme.of(context).textTheme.titleMedium),
          Text(NumberFormat.simpleCurrency().format(value),
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(color: color, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}

class _LineChartPainter extends CustomPainter {
  _LineChartPainter({required this.transactions});

  final List<TransactionModel> transactions;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..color = Colors.blue;

    final filtered = transactions
        .where((tx) => tx.type != 'transfer')
        .toList()
      ..sort((a, b) => a.date.compareTo(b.date));

    if (filtered.isEmpty) {
      return;
    }

    double cumulative = 0;
    final points = <Offset>[];
    final minDate = filtered.first.date;
    final maxDate = filtered.last.date;
    final totalDays = max(1, maxDate.difference(minDate).inDays);

    double minBalance = 0;
    double maxBalance = 0;

    for (final tx in filtered) {
      cumulative += tx.type == 'income' ? tx.amount : -tx.amount;
      minBalance = min(minBalance, cumulative);
      maxBalance = max(maxBalance, cumulative);
      final dx = ((tx.date.difference(minDate).inDays) / totalDays) * size.width;
      final dy = size.height - ((cumulative - minBalance) / max(1, maxBalance - minBalance)) * size.height;
      points.add(Offset(dx, dy));
    }

    final path = Path()
      ..moveTo(points.first.dx, points.first.dy);
    for (var i = 1; i < points.length; i++) {
      path.lineTo(points[i].dx, points[i].dy);
    }

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
