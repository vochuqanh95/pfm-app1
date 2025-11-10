/// Main landing page after authentication.
/// Greets the user and exposes quick actions.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:pfm_app/features/auth/domain/app_user.dart';
import 'package:pfm_app/features/auth/provider/auth_provider.dart';

/// Home page displayed to authenticated users.
class HomePage extends ConsumerWidget {
  /// Creates a [HomePage].
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<void> authState = ref.watch(authControllerProvider);
    final AsyncValue<AppUser?> currentUserAsync = ref.watch(currentAppUserProvider);

    return Scaffold(
      appBar: AppBar(
        title: currentUserAsync.when(
          data: (AppUser? user) => Text('Welcome, ${user?.name.isNotEmpty == true ? user!.name : 'Friend'}'),
          loading: () => const Text('Loading...'),
          error: (_, __) => const Text('Welcome'),
        ),
        actions: <Widget>[
          IconButton(
            onPressed: authState.isLoading
                ? null
                : () async {
                    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
                    try {
                      // Retrieves the latest ID token for demonstration purposes.
                      final String? token = await ref.read(authRepositoryProvider).getIdToken();
                      if (token == null) {
                        messenger.showSnackBar(
                          const SnackBar(content: Text('No active session was found.')),
                        );
                        return;
                      }
                      debugPrint('ID Token: $token');
                      messenger.showSnackBar(
                        const SnackBar(content: Text('ID token fetched. Check the debug console.')),
                      );
                    } catch (error) {
                      debugPrint('Error fetching token: $error');
                      messenger.showSnackBar(
                        const SnackBar(content: Text('Failed to fetch ID token. Please try again.')),
                      );
                    }
                  },
            icon: const Icon(Icons.vpn_key_outlined),
            tooltip: 'Get idToken',
          ),
          IconButton(
            onPressed: authState.isLoading
                ? null
                : () async {
                    try {
                      await ref.read(authControllerProvider.notifier).signOut();
                    } catch (error) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Failed to sign out. Please try again.')),
                      );
                    }
                  },
            icon: const Icon(Icons.logout),
            tooltip: 'Sign out',
          ),
        ],
      ),
      body: Center(
        child: currentUserAsync.when(
          data: (AppUser? user) {
            final String email = user?.email ?? '';
            final String name = user?.name.isNotEmpty == true ? user!.name : 'Finance Pro';
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  'Hello $name!',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 12),
                Text(
                  'You are signed in as',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  email,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
              ],
            );
          },
          loading: () => const CircularProgressIndicator(),
          error: (_, __) => const Text('We were unable to load your profile.'),
        ),
      ),
    );
  }
}
