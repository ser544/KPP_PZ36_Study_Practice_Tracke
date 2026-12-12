import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'core/config/app_config.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/data/auth_repository.dart';
import 'features/auth/state/auth_provider.dart';
import 'features/auth/state/session_data_sync.dart';
import 'features/practices/data/firestore_practice_repository.dart';
import 'features/practices/data/practice_repository.dart';
import 'features/practices/state/diary_provider.dart';
import 'features/practices/state/practices_provider.dart';
import 'features/practices/state/skills_provider.dart';
import 'features/practices/state/tasks_provider.dart';
import 'features/profile/data/avatar_storage.dart';
import 'features/profile/state/profile_provider.dart';

class PracticeTrackerApp extends StatefulWidget {
  const PracticeTrackerApp({super.key});

  @override
  State<PracticeTrackerApp> createState() => _PracticeTrackerAppState();
}

class _PracticeTrackerAppState extends State<PracticeTrackerApp> {
  /// One repository shared by all providers: the data is in Cloud Firestore.
  late final PracticeRepository _repository = FirestorePracticeRepository();

  @override
  void initState() {
    super.initState();
    _enableOfflineCache();
  }

  /// Firestore keeps a copy of the data on the device, so the lists can be
  /// opened without a network. Must be set before the first request.
  void _enableOfflineCache() {
    try {
      FirebaseFirestore.instance.settings = const Settings(
        persistenceEnabled: true,
      );
    } catch (_) {
      // Firestore is already running (hot restart): keep its settings.
    }
  }

  @override
  Widget build(BuildContext context) {
    // Providers sit above MaterialApp.router, so every route can read them.
    return MultiProvider(
      providers: [
        // The lists are loaded by SessionDataSync after the user signs in.
        ChangeNotifierProvider(create: (_) => PracticesProvider(_repository)),
        ChangeNotifierProvider(create: (_) => SkillsProvider(_repository)),
        // Tasks change the progress of a practice, so the overview numbers
        // are refreshed after every change.
        ChangeNotifierProvider(
          create: (context) => TasksProvider(
            _repository,
            onChanged: context.read<PracticesProvider>().loadStats,
          ),
        ),
        // Diary entries change the total hours of a practice.
        ChangeNotifierProvider(
          create: (context) => DiaryProvider(
            _repository,
            onChanged: context.read<PracticesProvider>().loadStats,
          ),
        ),
        // Profile photos are stored in Supabase Storage.
        ChangeNotifierProvider(
          create: (_) =>
              ProfileProvider(authRepository, storage: SupabaseAvatarStorage()),
        ),
        ChangeNotifierProvider(
          create: (_) =>
              AuthProvider(authRepository, onSignedOut: _repository.clear),
        ),
      ],
      child: SessionDataSync(
        child: MaterialApp.router(
          title: AppConfig.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          locale: const Locale('uk'),
          supportedLocales: const [Locale('uk')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          routerConfig: appRouter,

          builder: (context, child) {
            if (AppConfig.isDevelopment) {
              return Banner(
                message: 'DEV',
                location: BannerLocation.topEnd,
                color: Colors.orange,
                child: child ?? const SizedBox.shrink(),
              );
            }
            return child ?? const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}
