import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../auth/domain/app_user.dart';
import '../auth/provider/auth_provider.dart';
import '../common/models/models.dart';
import '../common/providers/repository_providers.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  static const List<_FeatureItem> _features = <_FeatureItem>[
    _FeatureItem('Wallets', Icons.account_balance_wallet, '/wallets'),
    _FeatureItem('Categories', Icons.category, '/categories'),
    _FeatureItem('Transactions', Icons.swap_horiz, '/transactions'),
    _FeatureItem('Budgets', Icons.flag, '/budgets'),
    _FeatureItem('Goals', Icons.savings, '/goals'),
    _FeatureItem('Bills', Icons.receipt_long, '/bills'),
    _FeatureItem('Reports', Icons.insights, '/reports'),
    _FeatureItem('Export CSV', Icons.ios_share, '/export'),
    _FeatureItem('Notifications', Icons.notifications, '/notifications'),
    _FeatureItem('Security', Icons.security, '/settings'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<AppUser?> currentUserAsync = ref.watch(currentAppUserProvider);
    final AsyncValue<List<Wallet>> wallets = ref.watch(
      walletStreamProvider((groupId: null, includeArchived: false)),
    );
    final AsyncValue<List<TransactionModel>> recentTransactions = ref.watch(
      transactionsByMonthProvider((month: DateTime.now(), groupId: null)),
    );

    return Scaffold(
      appBar: AppBar(
        title: currentUserAsync.when(
          data: (AppUser? user) => Text('Hi, ${user?.name.isNotEmpty == true ? user!.name : 'there'}'),
          loading: () => const Text('Loading...'),
          error: (_, __) => const Text('PFM'),
        ),
        actions: [
          IconButton(
            tooltip: 'Sign out',
            icon: const Icon(Icons.logout),
            onPressed: () => ref.read(authControllerProvider.notifier).signOut(),
          ),
        ],
      ),
      body: ListView(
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
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: <Widget>[
                      _SummaryChip(
                        label: 'Wallets',
                        value: wallets.maybeWhen(data: (list) => list.length, orElse: () => 0),
                        icon: Icons.account_balance_wallet,
                      ),
                      _SummaryChip(
                        label: 'Transactions (month)',
                        value: recentTransactions.maybeWhen(
                          data: (list) => list.length,
                          orElse: () => 0,
                        ),
                        icon: Icons.swap_vert,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text('Explore', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _features.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.1,
            ),
            itemBuilder: (context, index) {
              final _FeatureItem feature = _features[index];
              return _FeatureCard(feature: feature);
            },
          ),
        ],
      ),
    );
  }
}

class _SummaryChip extends StatelessWidget {
  const _SummaryChip({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final int value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Chip(
      avatar: Icon(icon, color: Theme.of(context).colorScheme.primary),
      label: Text('$value $label'),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    );
  }
}

class _FeatureItem {
  const _FeatureItem(this.label, this.icon, this.route);

  final String label;
  final IconData icon;
  final String route;
}

class _FeatureCard extends StatelessWidget {
  const _FeatureCard({required this.feature});

  final _FeatureItem feature;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => GoRouter.of(context).push(feature.route),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Icon(feature.icon, size: 36, color: Theme.of(context).colorScheme.primary),
              const SizedBox(height: 12),
              Text(feature.label, textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    );
  }
}
