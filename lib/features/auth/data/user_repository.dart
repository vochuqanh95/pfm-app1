/// Manages user-related Firestore operations.
/// Provides helpers for reading and writing profile data.

import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:pfm_app/features/auth/domain/app_user.dart';

/// Repository for Firestore user collections.
class UserRepository {
  /// Creates a [UserRepository] with optional custom [FirebaseFirestore].
  UserRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  /// Reference to a specific user document.
  DocumentReference<Map<String, dynamic>> userDoc(String uid) {
    return _firestore.collection('users').doc(uid);
  }

  /// Reference to a new wallet document.
  DocumentReference<Map<String, dynamic>> walletDoc() {
    return _firestore.collection('wallets').doc();
  }

  /// Creates the user document in Firestore.
  Future<void> createUserDoc(AppUser user) {
    return userDoc(user.userId).set(user.toMap());
  }

  /// Retrieves a user profile once.
  Future<AppUser?> getUser(String uid) async {
    final DocumentSnapshot<Map<String, dynamic>> snapshot =
        await userDoc(uid).get();
    if (!snapshot.exists || snapshot.data() == null) {
      return null;
    }
    return AppUser.fromMap(snapshot.data()!);
  }

  /// Watches the user profile for realtime updates.
  Stream<AppUser?> watchUser(String uid) {
    return userDoc(uid)
        .snapshots()
        .map((DocumentSnapshot<Map<String, dynamic>> snapshot) {
      if (!snapshot.exists || snapshot.data() == null) {
        return null;
      }
      return AppUser.fromMap(snapshot.data()!);
    });
  }

  /// Creates a default wallet document for the given user.
  Future<void> createDefaultWallet(String uid, String currency) {
    final DocumentReference<Map<String, dynamic>> walletRef = walletDoc();
    return walletRef.set(<String, dynamic>{
      'wallet_id': walletRef.id,
      'user_id': uid,
      'group_id': null,
      'name': 'Cash',
      'type': 'cash',
      'currency': currency,
      'opening_balance': 0,
      'balance': 0,
      'archived': false,
      'created_at': FieldValue.serverTimestamp(),
      'updated_at': FieldValue.serverTimestamp(),
    });
  }
}
