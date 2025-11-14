import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/models.dart';
import 'base_repository.dart';

class WalletRepository extends BaseRepository {
  WalletRepository({
    required super.firestore,
    required super.auth,
  });

  CollectionReference<Map<String, dynamic>> get _wallets =>
      db.collection('wallets');

  Future<String> createWallet({
    required String name,
    required String type,
    required String currency,
    double openingBalance = 0,
    String? groupId,
  }) async {
    final doc = _wallets.doc();
    final scope = groupId == null ? userScope() : Scope.forGroup(groupId);
    final timestamp = FieldValue.serverTimestamp();
    await doc.set({
      'wallet_id': doc.id,
      ...scope.toMap(),
      'name': name,
      'type': type,
      'currency': currency,
      'opening_balance': openingBalance,
      'balance': openingBalance,
      'archived': false,
      'created_at': timestamp,
      'updated_at': timestamp,
    });
    return doc.id;
  }

  Future<void> updateWallet({
    required String walletId,
    required Map<String, dynamic> updates,
  }) async {
    await _wallets.doc(walletId).update({
      ...updates,
      'updated_at': FieldValue.serverTimestamp(),
    });
  }

  Future<void> archiveWallet(String walletId, {required bool archived}) async {
    await _wallets.doc(walletId).update({
      'archived': archived,
      'updated_at': FieldValue.serverTimestamp(),
    });
  }

  Future<void> deleteWallet(String walletId) async {
    await _wallets.doc(walletId).delete();
  }

  Stream<List<Wallet>> watchMine({String? groupId, bool includeArchived = false}) {
    Query<Map<String, dynamic>> query = _wallets.orderBy('created_at', descending: true);
    if (groupId != null) {
      query = query.where('group_id', isEqualTo: groupId);
    } else {
      query = query.where('user_id', isEqualTo: currentUserId);
    }
    if (!includeArchived) {
      query = query.where('archived', isEqualTo: false);
    }
    return query.snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) => Wallet.fromMap(doc.data()))
          .toList(growable: false);
    });
  }

  Future<void> adjustBalance({
    required String walletId,
    required double delta,
  }) async {
    await db.runTransaction((transaction) async {
      final ref = _wallets.doc(walletId);
      final snap = await transaction.get(ref);
      if (!snap.exists) {
        throw RepositoryException('Wallet not found');
      }
      final data = snap.data()!;
      final currentBalance = (data['balance'] as num? ?? 0).toDouble();
      transaction.update(ref, {
        'balance': currentBalance + delta,
        'updated_at': FieldValue.serverTimestamp(),
      });
    });
  }

  Future<Wallet> getWallet(String walletId) async {
    final doc = await _wallets.doc(walletId).get();
    if (!doc.exists) {
      throw RepositoryException('Wallet not found');
    }
    return Wallet.fromMap(doc.data()!);
  }

  Future<void> transfer({
    required String fromWalletId,
    required String toWalletId,
    required double amount,
  }) async {
    if (fromWalletId == toWalletId) {
      throw RepositoryException('Wallets must be different');
    }
    await db.runTransaction((transaction) async {
      final fromRef = _wallets.doc(fromWalletId);
      final toRef = _wallets.doc(toWalletId);
      final fromSnap = await transaction.get(fromRef);
      final toSnap = await transaction.get(toRef);
      if (!fromSnap.exists || !toSnap.exists) {
        throw RepositoryException('Wallet not found');
      }
      final fromBalance = (fromSnap.data()!['balance'] as num? ?? 0).toDouble();
      final toBalance = (toSnap.data()!['balance'] as num? ?? 0).toDouble();
      transaction.update(fromRef, {
        'balance': fromBalance - amount,
        'updated_at': FieldValue.serverTimestamp(),
      });
      transaction.update(toRef, {
        'balance': toBalance + amount,
        'updated_at': FieldValue.serverTimestamp(),
      });
    });
  }
}
