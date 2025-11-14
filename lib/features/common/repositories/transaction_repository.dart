import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/models.dart';
import 'base_repository.dart';

class TransactionFilter {
  const TransactionFilter({
    this.walletId,
    this.categoryId,
    this.memberUserId,
    this.startDate,
    this.endDate,
    this.groupId,
  });

  final String? walletId;
  final String? categoryId;
  final String? memberUserId;
  final DateTime? startDate;
  final DateTime? endDate;
  final String? groupId;
}

class TransactionRepository extends BaseRepository {
  TransactionRepository({
    required super.firestore,
    required super.auth,
  });

  CollectionReference<Map<String, dynamic>> get _transactions =>
      db.collection('transactions');

  Future<String> _createTransaction({
    required String type,
    required String categoryId,
    required String walletId,
    double amount = 0,
    String? note,
    String? groupId,
    DateTime? when,
    String? fromWalletId,
    String? toWalletId,
    String? recurringRuleId,
    double? fxRate,
    String? imageUrl,
  }) async {
    final doc = _transactions.doc();
    final scope = groupId == null ? userScope() : Scope.forGroup(groupId);
    final timestamp = FieldValue.serverTimestamp();
    final dateValue = when != null ? Timestamp.fromDate(when) : timestamp;

    await db.runTransaction((transaction) async {
      final walletRef = db.collection('wallets').doc(walletId);
      final walletSnap = await transaction.get(walletRef);
      if (!walletSnap.exists) {
        throw RepositoryException('Wallet not found');
      }
      final data = walletSnap.data()!;
      final balance = (data['balance'] as num? ?? 0).toDouble();
      double newBalance = balance;
      if (type == 'expense') {
        newBalance -= amount;
      } else if (type == 'income') {
        newBalance += amount;
      }

      transaction.set(doc, {
        'transaction_id': doc.id,
        ...scope.toMap(),
        'user_id': currentUserId,
        'category_id': categoryId,
        'wallet_id': walletId,
        'from_wallet_id': fromWalletId,
        'to_wallet_id': toWalletId,
        'amount': amount,
        'currency': data['currency'] ?? 'USD',
        'fx_rate': fxRate,
        'type': type,
        'note': note,
        'image_url': imageUrl,
        'date': dateValue,
        'recurring_rule_id': recurringRuleId,
        'created_at': timestamp,
        'updated_at': timestamp,
      });

      transaction.update(walletRef, {
        'balance': newBalance,
        'updated_at': timestamp,
      });

      if (type == 'transfer') {
        if (fromWalletId == null || toWalletId == null) {
          throw RepositoryException('Transfer must specify both wallets');
        }
        if (fromWalletId == toWalletId) {
          throw RepositoryException('Transfer wallets must be different');
        }
        final fromRef = db.collection('wallets').doc(fromWalletId);
        final toRef = db.collection('wallets').doc(toWalletId);
        final fromSnap = await transaction.get(fromRef);
        final toSnap = await transaction.get(toRef);
        if (!fromSnap.exists || !toSnap.exists) {
          throw RepositoryException('Wallet not found for transfer');
        }
        final fromBalance = (fromSnap.data()!['balance'] as num? ?? 0).toDouble();
        final toBalance = (toSnap.data()!['balance'] as num? ?? 0).toDouble();
        transaction.update(fromRef, {
          'balance': fromBalance - amount,
          'updated_at': timestamp,
        });
        transaction.update(toRef, {
          'balance': toBalance + amount,
          'updated_at': timestamp,
        });
      }
    });

    return doc.id;
  }

  Future<String> createIncome({
    required String categoryId,
    required String walletId,
    required double amount,
    String? note,
    String? groupId,
    DateTime? when,
    String? recurringRuleId,
  }) {
    return _createTransaction(
      type: 'income',
      categoryId: categoryId,
      walletId: walletId,
      amount: amount,
      note: note,
      groupId: groupId,
      when: when,
      recurringRuleId: recurringRuleId,
    );
  }

  Future<String> createExpense({
    required String categoryId,
    required String walletId,
    required double amount,
    String? note,
    String? groupId,
    DateTime? when,
    String? recurringRuleId,
    String? imageUrl,
  }) {
    return _createTransaction(
      type: 'expense',
      categoryId: categoryId,
      walletId: walletId,
      amount: amount,
      note: note,
      groupId: groupId,
      when: when,
      recurringRuleId: recurringRuleId,
      imageUrl: imageUrl,
    );
  }

  Future<String> createTransfer({
    required String fromWalletId,
    required String toWalletId,
    required double amount,
    String? note,
    String? groupId,
    DateTime? when,
  }) {
    return _createTransaction(
      type: 'transfer',
      categoryId: 'transfer',
      walletId: fromWalletId,
      amount: amount,
      note: note,
      groupId: groupId,
      when: when,
      fromWalletId: fromWalletId,
      toWalletId: toWalletId,
    );
  }

  Stream<List<TransactionModel>> watchByMonth({
    required DateTime month,
    String? groupId,
  }) {
    final DateTime start = DateTime(month.year, month.month, 1);
    final DateTime end = DateTime(month.year, month.month + 1, 1);
    Query<Map<String, dynamic>> query = _transactions
        .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(start))
        .where('date', isLessThan: Timestamp.fromDate(end))
        .orderBy('date', descending: true);
    if (groupId != null) {
      query = query.where('group_id', isEqualTo: groupId);
    } else {
      query = query.where('user_id', isEqualTo: currentUserId);
    }
    return query.snapshots().map((snap) {
      return snap.docs.map((doc) => TransactionModel.fromMap(doc.data())).toList();
    });
  }

  Future<List<TransactionModel>> filter(TransactionFilter filter) async {
    Query<Map<String, dynamic>> query = _transactions.orderBy('date', descending: true);
    if (filter.groupId != null) {
      query = query.where('group_id', isEqualTo: filter.groupId);
    } else {
      query = query.where('user_id', isEqualTo: currentUserId);
    }
    if (filter.walletId != null) {
      query = query.where('wallet_id', isEqualTo: filter.walletId);
    }
    if (filter.categoryId != null) {
      query = query.where('category_id', isEqualTo: filter.categoryId);
    }
    if (filter.memberUserId != null) {
      query = query.where('user_id', isEqualTo: filter.memberUserId);
    }
    if (filter.startDate != null) {
      query = query.where(
        'date',
        isGreaterThanOrEqualTo: Timestamp.fromDate(filter.startDate!),
      );
    }
    if (filter.endDate != null) {
      query = query.where(
        'date',
        isLessThanOrEqualTo: Timestamp.fromDate(filter.endDate!),
      );
    }
    final snapshot = await query.get();
    return snapshot.docs.map((doc) => TransactionModel.fromMap(doc.data())).toList();
  }
}
