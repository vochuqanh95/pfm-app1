/// Handles Firebase Authentication operations.
/// Coordinates user creation with Firestore repositories.

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'package:pfm_app/features/auth/domain/app_user.dart';
import 'package:pfm_app/features/auth/data/user_repository.dart';

/// Provides authentication utilities for the app.
class AuthRepository {
  /// Creates an [AuthRepository] with optional dependencies for testing.
  AuthRepository({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
    UserRepository? userRepository,
    FlutterSecureStorage? secureStorage,
  })  : _auth = auth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance,
        _userRepository = userRepository ?? UserRepository(),
        _secureStorage = secureStorage ?? const FlutterSecureStorage();

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  final UserRepository _userRepository;
  final FlutterSecureStorage _secureStorage;

  /// Streams authentication state changes.
  Stream<User?> authState() {
    return _auth.authStateChanges();
  }

  /// Signs a user in using email and password credentials.
  Future<UserCredential> signInWithEmailPassword(String email, String password) async {
    try {
      // Firebase validates credentials and returns a user credential.
      final UserCredential credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return credential;
    } on FirebaseAuthException catch (error) {
      throw FirebaseAuthException(
        code: error.code,
        message: error.message ?? 'Unable to sign in. Please try again.',
      );
    }
  }

  /// Creates an account, stores the profile, and sets up a default wallet.
  Future<UserCredential> signUpWithEmailPassword({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      // Firebase creates the account and returns the new user credential.
      final UserCredential credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      final User? user = credential.user;
      if (user == null) {
        throw FirebaseAuthException(code: 'user-null', message: 'User was not created.');
      }

      final AppUser appUser = AppUser.fromFirebaseUser(user, name: name);
      final WriteBatch batch = _firestore.batch();

      // Prepare document references for batching both writes.
      final DocumentReference<Map<String, dynamic>> userRef = _userRepository.userDoc(user.uid);
      final DocumentReference<Map<String, dynamic>> walletRef = _userRepository.walletDoc();

      // Create the user document with profile information.
      batch.set(
        userRef,
        appUser.toMap(),
      );

      // Create the default cash wallet with server timestamps.
      batch.set(
        walletRef,
        <String, dynamic>{
          'wallet_id': walletRef.id,
          'user_id': user.uid,
          'group_id': null,
          'name': 'Cash',
          'type': 'cash',
          'currency': appUser.currency,
          'opening_balance': 0,
          'balance': 0,
          'archived': false,
          'created_at': FieldValue.serverTimestamp(),
          'updated_at': FieldValue.serverTimestamp(),
        },
      );

      // Commit both user and wallet documents together.
      await batch.commit();
      return credential;
    } on FirebaseAuthException catch (error) {
      throw FirebaseAuthException(
        code: error.code,
        message: error.message ?? 'Unable to create account. Please try again.',
      );
    }
  }

  /// Sends a password reset email via Firebase.
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (error) {
      throw FirebaseAuthException(
        code: error.code,
        message: error.message ?? 'Unable to send reset email. Please try again.',
      );
    }
  }

  /// Signs the current user out.
  Future<void> signOut() async {
    await _auth.signOut();
    // Remove the cached ID token so future sessions start cleanly.
    await _secureStorage.delete(key: 'id_token');
  }

  /// Retrieves the current ID token and stores it securely.
  Future<String?> getIdToken() async {
    final User? user = _auth.currentUser;
    if (user == null) {
      return null;
    }

    // Firebase issues a fresh ID token.
    final String token = await user.getIdToken();
    await _secureStorage.write(key: 'id_token', value: token);
    return token;
  }
}
