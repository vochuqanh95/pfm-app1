import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/models.dart';
import 'base_repository.dart';

class BillRepository extends BaseRepository {
  BillRepository({
    required super.firestore,
    required super.auth,
  });

  CollectionReference<Map<String, dynamic>> get _bills =>
      db.collection('bills');

  Future<String> create({
    required String name,
    required double amount,
    required DateTime dueDate,
    String status = 'unpaid',
    String? recurringRuleId,
    String? groupId,
  }) async {
    final doc = _bills.doc();
    final scope = groupId == null ? userScope() : Scope.forGroup(groupId);
    final timestamp = FieldValue.serverTimestamp();
    await doc.set({
      'bill_id': doc.id,
      ...scope.toMap(),
      'name': name,
      'amount': amount,
      'due_date': Timestamp.fromDate(dueDate),
      'status': status,
      'recurring_rule_id': recurringRuleId,
      'created_at': timestamp,
      'updated_at': timestamp,
    });
    return doc.id;
  }

  Future<void> update(String billId, Map<String, dynamic> updates) async {
    await _bills.doc(billId).update({
      ...updates,
      'updated_at': FieldValue.serverTimestamp(),
    });
  }

  Future<void> markPaid(String billId) async {
    await update(billId, {'status': 'paid'});
  }

  Future<void> delete(String billId) async {
    await _bills.doc(billId).delete();
  }

  Stream<List<Bill>> watch({String? groupId, String? status}) {
    Query<Map<String, dynamic>> query =
        _bills.orderBy('due_date', descending: false);
    if (groupId != null) {
      query = query.where('group_id', isEqualTo: groupId);
    } else {
      query = query.where('user_id', isEqualTo: currentUserId);
    }
    if (status != null) {
      query = query.where('status', isEqualTo: status);
    }
    return query.snapshots().map((snap) {
      return snap.docs.map((doc) => Bill.fromMap(doc.data())).toList();
    });
  }
}
