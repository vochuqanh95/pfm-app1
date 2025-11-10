/// Exposes authentication providers for Riverpod.
/// Includes controllers and user profile streams.

import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:pfm_app/features/auth/data/auth_repository.dart';
import 'package:pfm_app/features/auth/data/user_repository.dart';
import 'package:pfm_app/features/auth/domain/app_user.dart';

/// Provides access to [AuthRepository].
final Provider<AuthRepository> authRepositoryProvider = Provider<AuthRepository>((ProviderRef<AuthRepository> ref) {
  return AuthRepository();
});

/// Provides access to [UserRepository].
final Provider<UserRepository> userRepositoryProvider = Provider<UserRepository>((ProviderRef<UserRepository> ref) {
  return UserRepository();
});

/// Streams the Firebase authentication state.
final StreamProvider<User?> authStateProvider = StreamProvider<User?>((StreamProviderRef<User?> ref) {
  final AuthRepository repository = ref.watch(authRepositoryProvider);
  return repository.authState();
});

/// Streams the current [AppUser] profile.
final StreamProvider<AppUser?> currentAppUserProvider = StreamProvider<AppUser?>((StreamProviderRef<AppUser?> ref) {
  final AsyncValue<User?> authState = ref.watch(authStateProvider);
  final User? user = authState.asData?.value;
  if (user == null) {
    return Stream<AppUser?>.value(null);
  }
  final UserRepository repository = ref.watch(userRepositoryProvider);
  return repository.watchUser(user.uid);
});

/// Controls sign-in and sign-up actions.
class AuthController extends StateNotifier<AsyncValue<void>> {
  /// Creates an [AuthController] with the given repositories.
  AuthController({required AuthRepository authRepository})
      : _authRepository = authRepository,
        super(const AsyncData<void>(null));

  final AuthRepository _authRepository;

  /// Logs in using email and password.
  Future<void> login(String email, String password) async {
    state = const AsyncLoading<void>();
    try {
      await _authRepository.signInWithEmailPassword(email, password);
      state = const AsyncData<void>(null);
    } on FirebaseAuthException catch (error, stackTrace) {
      state = AsyncError<void>(error, stackTrace);
      rethrow;
    } catch (error, stackTrace) {
      state = AsyncError<void>(error, stackTrace);
      rethrow;
    }
  }

  /// Registers a new account and creates Firestore records.
  Future<void> register(String name, String email, String password) async {
    state = const AsyncLoading<void>();
    try {
      await _authRepository.signUpWithEmailPassword(name: name, email: email, password: password);
      state = const AsyncData<void>(null);
    } on FirebaseAuthException catch (error, stackTrace) {
      state = AsyncError<void>(error, stackTrace);
      rethrow;
    } catch (error, stackTrace) {
      state = AsyncError<void>(error, stackTrace);
      rethrow;
    }
  }

  /// Initiates a password reset email.
  Future<void> forgot(String email) async {
    state = const AsyncLoading<void>();
    try {
      await _authRepository.sendPasswordResetEmail(email);
      state = const AsyncData<void>(null);
    } on FirebaseAuthException catch (error, stackTrace) {
      state = AsyncError<void>(error, stackTrace);
      rethrow;
    } catch (error, stackTrace) {
      state = AsyncError<void>(error, stackTrace);
      rethrow;
    }
  }

  /// Signs out the current user.
  Future<void> signOut() async {
    state = const AsyncLoading<void>();
    try {
      await _authRepository.signOut();
      state = const AsyncData<void>(null);
    } catch (error, stackTrace) {
      state = AsyncError<void>(error, stackTrace);
      rethrow;
    }
  }
}

/// Provider for the [AuthController].
final StateNotifierProvider<AuthController, AsyncValue<void>> authControllerProvider =
    StateNotifierProvider<AuthController, AsyncValue<void>>((StateNotifierProviderRef<AuthController, AsyncValue<void>> ref) {
  final AuthRepository repository = ref.read(authRepositoryProvider);
  return AuthController(authRepository: repository);
});
