import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class RepositoryException implements Exception {
  RepositoryException(this.message);
  final String message;

  @override
  String toString() => 'RepositoryException: $message';
}

class Scope {
  const Scope._(this.userId, this.groupId);

  factory Scope.forUser(String userId) => Scope._(userId, null);

  factory Scope.forGroup(String groupId) => Scope._(null, groupId);

  final String? userId;
  final String? groupId;

  Map<String, dynamic> toMap() {
    return {
      'user_id': userId,
      'group_id': groupId,
    };
  }
}

abstract class BaseRepository {
  BaseRepository({
    required FirebaseFirestore firestore,
    required FirebaseAuth auth,
  })  : _firestore = firestore,
        _auth = auth;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  FirebaseFirestore get db => _firestore;
  FirebaseAuth get auth => _auth;

  String get currentUserId {
    final user = _auth.currentUser;
    if (user == null) {
      throw RepositoryException('User not logged in');
    }
    return user.uid;
  }

  Scope userScope([String? userId]) => Scope.forUser(userId ?? currentUserId);
}
