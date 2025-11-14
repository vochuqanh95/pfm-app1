import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/widgets/async_value_widget.dart';
import '../../common/models/models.dart';
import '../../common/providers/repository_providers.dart';

class WalletsPage extends ConsumerStatefulWidget {
  const WalletsPage({super.key});

  @override
  ConsumerState<WalletsPage> createState() => _WalletsPageState();
}

class _WalletsPageState extends ConsumerState<WalletsPage> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _balanceController = TextEditingController();
  String _type = 'cash';
  String _currency = 'USD';

  @override
  void dispose() {
    _nameController.dispose();
    _balanceController.dispose();
    super.dispose();
  }

  Future<void> _createWallet() async {
    final walletRepository = ref.read(walletRepositoryProvider);
    final String name = _nameController.text.trim();
    final double openingBalance = double.tryParse(_balanceController.text.trim()) ?? 0;
    if (name.isEmpty) {
      return;
    }
    await walletRepository.createWallet(
      name: name,
      type: _type,
      currency: _currency,
      openingBalance: openingBalance,
    );
    if (mounted) {
      Navigator.of(context).pop();
      _nameController.clear();
      _balanceController.clear();
      setState(() {
        _type = 'cash';
        _currency = 'USD';
      });
    }
  }

  void _openCreateDialog() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom + 24,
            left: 24,
            right: 24,
            top: 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text('Create wallet', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 16),
              TextField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Name'),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _type,
                items: const <DropdownMenuItem<String>>[
                  DropdownMenuItem(value: 'cash', child: Text('Cash')),
                  DropdownMenuItem(value: 'bank', child: Text('Bank')),
                  DropdownMenuItem(value: 'card', child: Text('Card')),
                  DropdownMenuItem(value: 'ewallet', child: Text('E-wallet')),
                ],
                onChanged: (value) => setState(() => _type = value ?? 'cash'),
                decoration: const InputDecoration(labelText: 'Type'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _balanceController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(labelText: 'Opening balance'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                initialValue: _currency,
                decoration: const InputDecoration(labelText: 'Currency'),
                onChanged: (value) => _currency = value.toUpperCase(),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _createWallet,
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
    final walletsAsync = ref.watch(
      walletStreamProvider((groupId: null, includeArchived: false)),
    );
    return Scaffold(
      appBar: AppBar(title: const Text('Wallets')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openCreateDialog,
        icon: const Icon(Icons.add),
        label: const Text('Add'),
      ),
      body: AsyncValueWidget<List<Wallet>>(
        value: walletsAsync,
        data: (wallets) {
          if (wallets.isEmpty) {
            return const Center(child: Text('Create your first wallet.'));
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemBuilder: (context, index) {
              final wallet = wallets[index];
              final formatter = NumberFormat.simpleCurrency(name: wallet.currency);
              return Card(
                child: ListTile(
                  title: Text(wallet.name),
                  subtitle: Text(wallet.type.toUpperCase()),
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: <Widget>[
                      Text(formatter.format(wallet.balance)),
                      if (wallet.archived)
                        const Text('Archived', style: TextStyle(color: Colors.grey)),
                    ],
                  ),
                ),
              );
            },
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemCount: wallets.length,
          );
        },
      ),
    );
  }
}
