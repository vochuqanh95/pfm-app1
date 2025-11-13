import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/models.dart';
import 'base_repository.dart';

class RecurringRuleRepository extends BaseRepository {
  RecurringRuleRepository({
    required super.firestore,
    required super.auth,
  });

  CollectionReference<Map<String, dynamic>> get _rules =>
      db.collection('recurring_rules');

  Future<String> create({
    required String entityType,
    required String frequency,
    int interval = 1,
    String? byDay,
    required DateTime startDate,
    DateTime? endDate,
    bool active = true,
    String? groupId,
  }) async {
    final doc = _rules.doc();
    final scope = groupId == null ? userScope() : Scope.forGroup(groupId);
    final timestamp = FieldValue.serverTimestamp();
    await doc.set({
      'recurring_rule_id': doc.id,
      ...scope.toMap(),
      'owner_user_id': currentUserId,
      'entity_type': entityType,
      'frequency': frequency,
      'interval': interval,
      'by_day': byDay,
      'start_date': Timestamp.fromDate(startDate),
      'end_date': endDate != null ? Timestamp.fromDate(endDate) : null,
      'active': active,
      'next_run_at': timestamp,
      'created_at': timestamp,
      'updated_at': timestamp,
    });
    return doc.id;
  }

  Future<void> update(String ruleId, Map<String, dynamic> updates) async {
    await _rules.doc(ruleId).update({
      ...updates,
      'updated_at': FieldValue.serverTimestamp(),
    });
  }

  Future<void> delete(String ruleId) async {
    await _rules.doc(ruleId).delete();
  }

  Stream<List<RecurringRule>> watch({String? groupId, String? entityType}) {
    Query<Map<String, dynamic>> query =
        _rules.orderBy('next_run_at', descending: false);
    if (groupId != null) {
      query = query.where('group_id', isEqualTo: groupId);
    } else {
      query = query.where('owner_user_id', isEqualTo: currentUserId);
    }
    if (entityType != null) {
      query = query.where('entity_type', isEqualTo: entityType);
    }
    return query.snapshots().map((snap) {
      return snap.docs.map((doc) => RecurringRule.fromMap(doc.data())).toList();
    });
  }
}
