import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:pfm_app/core/router.dart';
import 'package:pfm_app/core/theme.dart';
import 'package:pfm_app/firebase_options.dart';

Future<void> _safeInitFirebase() async {
  try {
    Firebase.app();
    debugPrint('Firebase.app() already available');
    return;
  } catch (_) {
    // no-op -> need to init
  }

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    debugPrint('Firebase.initializeApp() completed');
  } catch (e) {
    final text = e.toString();
    if (text.contains('duplicate-app') ||
        text.contains('already exists') ||
        text.contains('A Firebase App named')) {
      debugPrint('Firebase already initialized (ignored): $e');
    } else {
      debugPrint('Firebase init unexpected error (continuing): $e');
    }
  }

  // Extra debug: list initialized apps
  try {
    final apps = Firebase.apps;
    debugPrint(
        'Firebase.apps count=${apps.length}; names=${apps.map((a) => a.name).toList()}');
  } catch (e) {
    debugPrint('Error listing Firebase.apps: $e');
  }
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await _safeInitFirebase();

  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    return MaterialApp.router(
      title: 'Personal Finance Manager',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      routerConfig: router,
    );
  }
}
