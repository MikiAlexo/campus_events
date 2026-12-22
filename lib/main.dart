import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:campus_events_clubs/core/preferences/preferences_store.dart';
import 'package:campus_events_clubs/core/router/app_router.dart';
import 'package:campus_events_clubs/core/theme/app_theme.dart';
import 'package:campus_events_clubs/features/profile/presentation/settings_providers.dart';
import 'package:campus_events_clubs/firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  final SharedPreferences preferences = await SharedPreferences.getInstance();
  runApp(
    ProviderScope(
      overrides: [
        preferencesStoreProvider.overrideWithValue(
          SharedPreferencesStore(preferences),
        ),
      ],
      child: const CampusEventsApp(),
    ),
  );
}

/// Root application widget for Campus Events and Clubs.
class CampusEventsApp extends ConsumerWidget {
  const CampusEventsApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppSettings settings = ref.watch(settingsProvider);

    return MaterialApp.router(
      title: 'Campus Events & Clubs',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: settings.themeMode,
      routerConfig: appRouter,
      debugShowCheckedModeBanner: false,
    );
  }
}
