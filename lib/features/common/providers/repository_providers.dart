import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/models.dart';
import '../repositories/bill_repository.dart';
import '../repositories/budget_repository.dart';
import '../repositories/category_repository.dart';
import '../repositories/debt_repository.dart';
import '../repositories/goal_repository.dart';
import '../repositories/notification_repository.dart';
import '../repositories/recurring_rule_repository.dart';
import '../repositories/transaction_repository.dart';
import '../repositories/wallet_repository.dart';

final Provider<FirebaseFirestore> firestoreProvider =
    Provider<FirebaseFirestore>((ref) => FirebaseFirestore.instance);

final Provider<FirebaseAuth> firebaseAuthProvider =
    Provider<FirebaseAuth>((ref) => FirebaseAuth.instance);

WalletRepository _walletRepository(Ref ref) {
  return WalletRepository(
    firestore: ref.watch(firestoreProvider),
    auth: ref.watch(firebaseAuthProvider),
  );
}

final Provider<WalletRepository> walletRepositoryProvider =
    Provider<WalletRepository>(_walletRepository);

final StreamProviderFamily<List<Wallet>, ({String? groupId, bool includeArchived})>
    walletStreamProvider =
    StreamProvider.family<List<Wallet>, ({String? groupId, bool includeArchived})>(
  (ref, query) {
    return ref.watch(walletRepositoryProvider).watchMine(
          groupId: query.groupId,
          includeArchived: query.includeArchived,
        );
  },
);

final Provider<CategoryRepository> categoryRepositoryProvider =
    Provider<CategoryRepository>((ref) {
  return CategoryRepository(
    firestore: ref.watch(firestoreProvider),
    auth: ref.watch(firebaseAuthProvider),
  );
});

final StreamProviderFamily<List<Category>, ({String? groupId, String? type})>
    categoryStreamProvider = StreamProvider.family(
  (ref, query) => ref.watch(categoryRepositoryProvider).watchByScope(
        groupId: query.groupId,
        type: query.type,
      ),
);

final StreamProviderFamily<Map<String, List<Category>>, String?>
    categoryTreeProvider = StreamProvider.family(
  (ref, groupId) => ref.watch(categoryRepositoryProvider).watchTree(
        groupId: groupId,
      ),
);

final Provider<TransactionRepository> transactionRepositoryProvider =
    Provider<TransactionRepository>((ref) {
  return TransactionRepository(
    firestore: ref.watch(firestoreProvider),
    auth: ref.watch(firebaseAuthProvider),
  );
});

final StreamProviderFamily<List<TransactionModel>, ({DateTime month, String? groupId})>
    transactionsByMonthProvider = StreamProvider.family(
  (ref, query) => ref.watch(transactionRepositoryProvider).watchByMonth(
        month: query.month,
        groupId: query.groupId,
      ),
);

final FutureProviderFamily<List<TransactionModel>, TransactionFilter>
    transactionFilterProvider = FutureProvider.family(
  (ref, filter) => ref.watch(transactionRepositoryProvider).filter(filter),
);

final Provider<BudgetRepository> budgetRepositoryProvider =
    Provider<BudgetRepository>((ref) {
  return BudgetRepository(
    firestore: ref.watch(firestoreProvider),
    auth: ref.watch(firebaseAuthProvider),
  );
});

final StreamProviderFamily<List<Budget>, String?> budgetStreamProvider =
    StreamProvider.family(
  (ref, groupId) => ref.watch(budgetRepositoryProvider).watch(groupId: groupId),
);

final FutureProviderFamily<BudgetUsage, Budget> budgetUsageProvider =
    FutureProvider.family(
  (ref, budget) => ref.watch(budgetRepositoryProvider).usage(budget),
);

final Provider<GoalRepository> goalRepositoryProvider =
    Provider<GoalRepository>((ref) {
  return GoalRepository(
    firestore: ref.watch(firestoreProvider),
    auth: ref.watch(firebaseAuthProvider),
  );
});

final Provider<GoalContributionRepository> goalContributionRepositoryProvider =
    Provider<GoalContributionRepository>((ref) {
  return GoalContributionRepository(
    firestore: ref.watch(firestoreProvider),
    auth: ref.watch(firebaseAuthProvider),
  );
});

final StreamProviderFamily<List<Goal>, String?> goalStreamProvider =
    StreamProvider.family(
  (ref, groupId) => ref.watch(goalRepositoryProvider).watch(groupId: groupId),
);

final StreamProviderFamily<List<GoalContribution>, String>
    goalContributionStreamProvider = StreamProvider.family(
  (ref, goalId) =>
      ref.watch(goalContributionRepositoryProvider).watchByGoal(goalId),
);

final Provider<BillRepository> billRepositoryProvider =
    Provider<BillRepository>((ref) {
  return BillRepository(
    firestore: ref.watch(firestoreProvider),
    auth: ref.watch(firebaseAuthProvider),
  );
});

final StreamProviderFamily<List<Bill>, ({String? groupId, String? status})>
    billStreamProvider = StreamProvider.family(
  (ref, query) => ref.watch(billRepositoryProvider).watch(
        groupId: query.groupId,
        status: query.status,
      ),
);

final Provider<RecurringRuleRepository> recurringRuleRepositoryProvider =
    Provider<RecurringRuleRepository>((ref) {
  return RecurringRuleRepository(
    firestore: ref.watch(firestoreProvider),
    auth: ref.watch(firebaseAuthProvider),
  );
});

final StreamProviderFamily<List<RecurringRule>, ({String? groupId, String? entityType})>
    recurringRuleStreamProvider = StreamProvider.family(
  (ref, query) => ref.watch(recurringRuleRepositoryProvider).watch(
        groupId: query.groupId,
        entityType: query.entityType,
      ),
);

final Provider<DebtRepository> debtRepositoryProvider =
    Provider<DebtRepository>((ref) {
  return DebtRepository(
    firestore: ref.watch(firestoreProvider),
    auth: ref.watch(firebaseAuthProvider),
  );
});

final Provider<DebtPaymentRepository> debtPaymentRepositoryProvider =
    Provider<DebtPaymentRepository>((ref) {
  return DebtPaymentRepository(
    firestore: ref.watch(firestoreProvider),
    auth: ref.watch(firebaseAuthProvider),
  );
});

final StreamProviderFamily<List<Debt>, String?> debtStreamProvider =
    StreamProvider.family(
  (ref, groupId) => ref.watch(debtRepositoryProvider).watch(groupId: groupId),
);

final StreamProviderFamily<List<DebtPayment>, String>
    debtPaymentsStreamProvider = StreamProvider.family(
  (ref, debtId) =>
      ref.watch(debtPaymentRepositoryProvider).watchByDebt(debtId),
);

final Provider<NotificationRepository> notificationRepositoryProvider =
    Provider<NotificationRepository>((ref) {
  return NotificationRepository(
    firestore: ref.watch(firestoreProvider),
    auth: ref.watch(firebaseAuthProvider),
  );
});

final StreamProvider<List<NotificationMessage>> notificationStreamProvider =
    StreamProvider((ref) {
  return ref.watch(notificationRepositoryProvider).watchMine();
});
