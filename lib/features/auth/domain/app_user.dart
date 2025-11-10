/// Represents a user profile stored in Firestore.
/// Includes helper methods for conversions.

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Model for application user data.
class AppUser {
  /// Converts Firestore timestamp or date objects into [DateTime].
  static DateTime _timestampToDate(Object? value) {
    if (value is Timestamp) {
      return value.toDate();
    }
    if (value is DateTime) {
      return value;
    }
    return DateTime.now();
  }

  /// Creates an [AppUser] instance.
  const AppUser({
    required this.userId,
    required this.name,
    required this.email,
    this.currency = 'VND',
    this.language = 'vi',
    required this.createdAt,
    required this.updatedAt,
  });

  /// Firebase uid.
  final String userId;

  /// Display name provided by the user.
  final String name;

  /// Email address used for sign in.
  final String email;

  /// Preferred currency.
  final String currency;

  /// Preferred language code.
  final String language;

  /// When the profile was created.
  final DateTime createdAt;

  /// When the profile was last updated.
  final DateTime updatedAt;

  /// Creates a copy with updated fields.
  AppUser copyWith({
    String? userId,
    String? name,
    String? email,
    String? currency,
    String? language,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return AppUser(
      userId: userId ?? this.userId,
      name: name ?? this.name,
      email: email ?? this.email,
      currency: currency ?? this.currency,
      language: language ?? this.language,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Converts the object into a Firestore-friendly map.
  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'user_id': userId,
      'name': name,
      'email': email,
      'currency': currency,
      'language': language,
      'created_at': Timestamp.fromDate(createdAt),
      'updated_at': Timestamp.fromDate(updatedAt),
    };
  }

  /// Builds an [AppUser] from Firestore data.
  factory AppUser.fromMap(Map<String, dynamic> data) {
    return AppUser(
      userId: data['user_id'] as String,
      name: data['name'] as String? ?? '',
      email: data['email'] as String? ?? '',
      currency: data['currency'] as String? ?? 'VND',
      language: data['language'] as String? ?? 'vi',
      createdAt: _timestampToDate(data['created_at']),
      updatedAt: _timestampToDate(data['updated_at']),
    );
  }

  /// Builds a default [AppUser] from a Firebase [User].
  factory AppUser.fromFirebaseUser(User user, {String name = ''}) {
    final DateTime now = DateTime.now();
    return AppUser(
      userId: user.uid,
      name: name.isNotEmpty ? name : (user.displayName ?? ''),
      email: user.email ?? '',
      createdAt: now,
      updatedAt: now,
    );
  }
}
