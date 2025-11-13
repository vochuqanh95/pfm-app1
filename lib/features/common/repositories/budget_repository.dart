import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/models.dart';
import 'base_repository.dart';

class BudgetUsage {
  const BudgetUsage({required this.budget, required this.spent});

  final Budget budget;
  final double spent;

  double get percentUsed => budget.amount == 0
      ? 0
      : (spent / budget.amount).clamp(0, double.infinity);
}

class BudgetRepository extends BaseRepository {
  BudgetRepository({
    required super.firestore,
    required super.auth,
  });

  CollectionReference<Map<String, dynamic>> get _budgets =>
      db.collection('budgets');

  Future<String> create({
    required String categoryId,
    required double amount,
    required DateTime startDate,
    required DateTime endDate,
    double? alertThreshold,
    String? groupId,
  }) async {
    final doc = _budgets.doc();
    final scope = groupId == null ? userScope() : Scope.forGroup(groupId);
    final timestamp = FieldValue.serverTimestamp();
    await doc.set({
      'budget_id': doc.id,
      ...scope.toMap(),
      'category_id': categoryId,
      'amount': amount,
      'start_date': Timestamp.fromDate(startDate),
      'end_date': Timestamp.fromDate(endDate),
      'alert_threshold': alertThreshold,
      'created_at': timestamp,
      'updated_at': timestamp,
    });
    return doc.id;
  }

  Future<void> update(String budgetId, Map<String, dynamic> updates) async {
    await _budgets.doc(budgetId).update({
      ...updates,
      'updated_at': FieldValue.serverTimestamp(),
    });
  }

  Future<void> delete(String budgetId) async {
    await _budgets.doc(budgetId).delete();
  }

  Stream<List<Budget>> watch({String? groupId}) {
    Query<Map<String, dynamic>> query =
        _budgets.orderBy('start_date', descending: true);
    if (groupId != null) {
      query = query.where('group_id', isEqualTo: groupId);
    } else {
      query = query.where('user_id', isEqualTo: currentUserId);
    }
    return query.snapshots().map((snap) {
      return snap.docs.map((doc) => Budget.fromMap(doc.data())).toList();
    });
  }

  Future<double> _totalExpenseForBudget(Budget budget) async {
    Query<Map<String, dynamic>> query = db
        .collection('transactions')
        .where('type', isEqualTo: 'expense')
        .where('category_id', isEqualTo: budget.categoryId)
        .where(
          'date',
          isGreaterThanOrEqualTo: Timestamp.fromDate(budget.startDate),
        )
        .where(
          'date',
          isLessThanOrEqualTo: Timestamp.fromDate(budget.endDate),
        );
    if (budget.groupId != null) {
      query = query.where('group_id', isEqualTo: budget.groupId);
    } else {
      query = query.where('user_id', isEqualTo: currentUserId);
    }
    final snap = await query.get();
    double total = 0;
    for (final doc in snap.docs) {
      total += (doc.data()['amount'] as num? ?? 0).toDouble();
    }
    return total;
  }

  Future<BudgetUsage> usage(Budget budget) async {
    final spent = await _totalExpenseForBudget(budget);
    return BudgetUsage(budget: budget, spent: spent);
  }
}
