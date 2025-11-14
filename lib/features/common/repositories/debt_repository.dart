import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/models.dart';
import 'base_repository.dart';

class DebtRepository extends BaseRepository {
  DebtRepository({
    required super.firestore,
    required super.auth,
  });

  CollectionReference<Map<String, dynamic>> get _debts =>
      db.collection('debts');

  Future<String> create({
    required String name,
    required double amount,
    required double interestRate,
    required DateTime dueDate,
    String? groupId,
  }) async {
    final doc = _debts.doc();
    final scope = groupId == null ? userScope() : Scope.forGroup(groupId);
    final timestamp = FieldValue.serverTimestamp();
    await doc.set({
      'debt_id': doc.id,
      ...scope.toMap(),
      'name': name,
      'amount': amount,
      'interest_rate': interestRate,
      'due_date': Timestamp.fromDate(dueDate),
      'created_at': timestamp,
      'updated_at': timestamp,
    });
    return doc.id;
  }

  Future<void> update(String debtId, Map<String, dynamic> updates) async {
    await _debts.doc(debtId).update({
      ...updates,
      'updated_at': FieldValue.serverTimestamp(),
    });
  }

  Future<void> delete(String debtId) async {
    await _debts.doc(debtId).delete();
  }

  Stream<List<Debt>> watch({String? groupId}) {
    Query<Map<String, dynamic>> query =
        _debts.orderBy('due_date', descending: false);
    if (groupId != null) {
      query = query.where('group_id', isEqualTo: groupId);
    } else {
      query = query.where('user_id', isEqualTo: currentUserId);
    }
    return query.snapshots().map((snap) {
      return snap.docs.map((doc) => Debt.fromMap(doc.data())).toList();
    });
  }
}

class DebtPaymentRepository extends BaseRepository {
  DebtPaymentRepository({
    required super.firestore,
    required super.auth,
  });

  CollectionReference<Map<String, dynamic>> get _payments =>
      db.collection('debt_payments');

  Future<String> recordPayment({
    required String debtId,
    required String walletId,
    required double amount,
    DateTime? paidAt,
    String? note,
  }) async {
    final doc = _payments.doc();
    final timestamp = FieldValue.serverTimestamp();
    await db.runTransaction((transaction) async {
      final debtRef = db.collection('debts').doc(debtId);
      final debtSnap = await transaction.get(debtRef);
      if (!debtSnap.exists) {
        throw RepositoryException('Debt not found');
      }
      final currentAmount = (debtSnap.data()!['amount'] as num? ?? 0).toDouble();
      transaction.update(debtRef, {
        'amount': (currentAmount - amount).clamp(0, double.infinity),
        'updated_at': timestamp,
      });
      transaction.set(doc, {
        'payment_id': doc.id,
        'debt_id': debtId,
        'wallet_id': walletId,
        'amount': amount,
        'paid_at': paidAt != null ? Timestamp.fromDate(paidAt) : timestamp,
        'note': note,
        'created_at': timestamp,
      });
    });
    return doc.id;
  }

  Stream<List<DebtPayment>> watchByDebt(String debtId) {
    return _payments
        .where('debt_id', isEqualTo: debtId)
        .orderBy('paid_at', descending: true)
        .snapshots()
        .map((snap) =>
            snap.docs.map((doc) => DebtPayment.fromMap(doc.data())).toList());
  }
}
