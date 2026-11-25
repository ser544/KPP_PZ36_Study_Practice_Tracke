import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'core/router/app_router.dart';
import 'core/storage/local_store.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/data/auth_repository.dart';
import 'features/auth/state/auth_provider.dart';
import 'features/practices/data/mock_practice_repository.dart';
import 'features/practices/data/practice_repository.dart';
import 'features/practices/state/diary_provider.dart';
import 'features/practices/state/practices_provider.dart';
import 'features/practices/state/skills_provider.dart';
import 'features/practices/state/tasks_provider.dart';
import 'features/profile/state/profile_provider.dart';

class PracticeTrackerApp extends StatefulWidget {
  const PracticeTrackerApp({super.key});

  @override
  State<PracticeTrackerApp> createState() => _PracticeTrackerAppState();
}

class _PracticeTrackerAppState extends State<PracticeTrackerApp> {
  /// One repository shared by all providers (hardcoded demo data for now).
  /// Everything the user changes is saved on the device with SharedPreferences.
  final PracticeRepository _repository =
      MockPracticeRepository(store: PrefsLocalStore());

  @override
  Widget build(BuildContext context) {
    // Providers sit above MaterialApp.router, so every route can read them.
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => PracticesProvider(_repository)..load(),
        ),
        ChangeNotifierProvider(
          create: (_) => SkillsProvider(_repository)..load(),
        ),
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
        ChangeNotifierProvider(create: (_) => ProfileProvider(authRepository)),
        // Sign-out also clears the data stored on the device (FR22).
        ChangeNotifierProvider(
          create: (context) {
            final practices = context.read<PracticesProvider>();
            final skills = context.read<SkillsProvider>();
            final tasks = context.read<TasksProvider>();
            final diary = context.read<DiaryProvider>();

            return AuthProvider(
              authRepository,
              onSignedOut: () async {
                await _repository.clear();
                tasks.clear();
                diary.clear();
                await skills.load();
                await practices.reset();
              },
            );
          },
        ),
      ],
      child: MaterialApp.router(
        title: 'Трекер навчальної практики',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        // Ukrainian texts in system widgets such as the date picker.
        locale: const Locale('uk'),
        supportedLocales: const [Locale('uk')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        routerConfig: appRouter,
      ),
    );
  }
}
