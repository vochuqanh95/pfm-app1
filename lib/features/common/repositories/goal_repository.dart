import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/models.dart';
import 'base_repository.dart';

class GoalRepository extends BaseRepository {
  GoalRepository({
    required super.firestore,
    required super.auth,
  });

  CollectionReference<Map<String, dynamic>> get _goals =>
      db.collection('goals');

  Future<String> create({
    required String name,
    required double targetAmount,
    DateTime? deadline,
    String? groupId,
  }) async {
    final doc = _goals.doc();
    final scope = groupId == null ? userScope() : Scope.forGroup(groupId);
    final timestamp = FieldValue.serverTimestamp();
    await doc.set({
      'goal_id': doc.id,
      ...scope.toMap(),
      'name': name,
      'target_amount': targetAmount,
      'saved_amount': 0,
      'deadline': deadline != null ? Timestamp.fromDate(deadline) : null,
      'created_at': timestamp,
      'updated_at': timestamp,
    });
    return doc.id;
  }

  Future<void> update(String goalId, Map<String, dynamic> updates) async {
    await _goals.doc(goalId).update({
      ...updates,
      'updated_at': FieldValue.serverTimestamp(),
    });
  }

  Future<void> delete(String goalId) async {
    await _goals.doc(goalId).delete();
  }

  Stream<List<Goal>> watch({String? groupId}) {
    Query<Map<String, dynamic>> query =
        _goals.orderBy('deadline', descending: false);
    if (groupId != null) {
      query = query.where('group_id', isEqualTo: groupId);
    } else {
      query = query.where('user_id', isEqualTo: currentUserId);
    }
    return query.snapshots().map((snap) {
      return snap.docs.map((doc) => Goal.fromMap(doc.data())).toList();
    });
  }
}

class GoalContributionRepository extends BaseRepository {
  GoalContributionRepository({
    required super.firestore,
    required super.auth,
  });

  CollectionReference<Map<String, dynamic>> get _contribs =>
      db.collection('goal_contributions');

  Future<String> contribute({
    required String goalId,
    required String walletId,
    required double amount,
    String? note,
    DateTime? contributedAt,
  }) async {
    final doc = _contribs.doc();
    final timestamp = FieldValue.serverTimestamp();
    await db.runTransaction((transaction) async {
      final goalRef = db.collection('goals').doc(goalId);
      final goalSnap = await transaction.get(goalRef);
      if (!goalSnap.exists) {
        throw RepositoryException('Goal not found');
      }
      final currentSaved =
          (goalSnap.data()!['saved_amount'] as num? ?? 0).toDouble();
      transaction.update(goalRef, {
        'saved_amount': currentSaved + amount,
        'updated_at': timestamp,
      });
      transaction.set(doc, {
        'contrib_id': doc.id,
        'goal_id': goalId,
        'wallet_id': walletId,
        'amount': amount,
        'contributed_at': contributedAt != null
            ? Timestamp.fromDate(contributedAt)
            : timestamp,
        'note': note,
        'created_at': timestamp,
      });
    });
    return doc.id;
  }

  Stream<List<GoalContribution>> watchByGoal(String goalId) {
    return _contribs
        .where('goal_id', isEqualTo: goalId)
        .orderBy('contributed_at', descending: true)
        .snapshots()
        .map((snap) =>
            snap.docs.map((doc) => GoalContribution.fromMap(doc.data())).toList());
  }
}
