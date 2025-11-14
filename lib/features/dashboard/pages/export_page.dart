import 'dart:ui';

import 'package:csv/csv.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';

import '../../common/models/models.dart';
import '../../common/providers/repository_providers.dart';

class ExportPage extends ConsumerWidget {
  const ExportPage({super.key});

  Future<void> _export(BuildContext context, WidgetRef ref) async {
    final filter = TransactionFilter(
      startDate: DateTime(2000),
      endDate: DateTime.now(),
    );
    final transactions = await ref.read(transactionFilterProvider(filter).future);
    if (transactions.isEmpty) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No transactions to export.')),
        );
      }
      return;
    }
    final headers = <String>["date", "type", "amount", "currency", "wallet", "category", "note"];
    final rows = <List<dynamic>>[
      headers,
      ...transactions.map((tx) => <dynamic>[
            DateFormat.yMd().add_Hm().format(tx.date),
            tx.type,
            tx.amount,
            tx.currency,
            tx.walletId,
            tx.categoryId,
            tx.note ?? '',
          ]),
    ];
    final csv = const ListToCsvConverter().convert(rows);
    final box = context.findRenderObject() as RenderBox?;
    await Share.share(
      csv,
      subject: 'PFM transactions export',
      sharePositionOrigin: box?.localToGlobal(Offset.zero) & box.size,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Export CSV')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text('Export all transactions as CSV.',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            const Text('The CSV includes date, type, amount, wallet, category and note.'),
            const Spacer(),
            FilledButton.icon(
              onPressed: () => _export(context, ref),
              icon: const Icon(Icons.ios_share),
              label: const Text('Export now'),
            ),
          ],
        ),
      ),
    );
  }
}
