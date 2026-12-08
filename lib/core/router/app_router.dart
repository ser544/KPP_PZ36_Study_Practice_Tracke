import 'package:go_router/go_router.dart';

import '../../features/auth/data/auth_repository.dart';
import '../../features/auth/presentation/forgot_password_screen.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/register_screen.dart';
import '../../features/practices/presentation/diary_entry_screen.dart';
import '../../features/practices/presentation/diary_screen.dart';
import '../../features/practices/presentation/diary_form_screen.dart';
import '../../features/practices/presentation/practice_details_screen.dart';
import '../../features/practices/presentation/practice_form_screen.dart';
import '../../features/practices/presentation/practices_list_screen.dart';
import '../../features/practices/presentation/skill_details_screen.dart';
import '../../features/practices/presentation/skill_form_screen.dart';
import '../../features/practices/presentation/skills_screen.dart';
import '../../features/practices/presentation/task_details_screen.dart';
import '../../features/practices/presentation/task_form_screen.dart';
import '../../features/practices/presentation/tasks_screen.dart';
import '../../features/profile/presentation/change_password_screen.dart';
import '../../features/profile/presentation/edit_profile_screen.dart';
import '../../features/profile/presentation/profile_screen.dart';
import '../analytics/app_analytics.dart';
import '../forms/unsaved_changes.dart';
import '../layout/app_shell.dart';
import 'app_routes.dart';
import 'auth_refresh_notifier.dart';

/// Екрани, доступні без входу.
const _publicPaths = {
  AppRoutes.login,
  AppRoutes.register,
  AppRoutes.forgotPassword,
};

final GoRouter appRouter = GoRouter(
  initialLocation: AppRoutes.login,
  observers: [AppAnalytics.observer],
  refreshListenable: AuthRefreshNotifier(authRepository.authStateChanges()),
  redirect: (context, state) {
    final signedIn = authRepository.isSignedIn;
    final isPublic = _publicPaths.contains(state.uri.path);

    if (!signedIn && !isPublic) return AppRoutes.login;
    if (signedIn && isPublic) return AppRoutes.practices;
    return null;
  },
  routes: [
    GoRoute(
      path: AppRoutes.login,
      builder: (context, state) => const LoginScreen(),
    ),
    GoRoute(
      path: AppRoutes.register,
      builder: (context, state) => const RegisterScreen(),
    ),
    GoRoute(
      path: AppRoutes.forgotPassword,
      builder: (context, state) => const ForgotPasswordScreen(),
    ),
    ShellRoute(
      builder: (context, state, child) =>
          AppShell(currentPath: state.uri.path, child: child),
      routes: [
        GoRoute(
          path: AppRoutes.practices,
          builder: (context, state) => const PracticesListScreen(),
        ),
        // '/practices/new' must stay above '/practices/:id', otherwise
        // "new" would be treated as a practice id.
        GoRoute(
          path: AppRoutes.practiceNew,
          onExit: confirmLeaveForm,
          builder: (context, state) => const PracticeFormScreen(),
        ),
        GoRoute(
          path: AppRoutes.practiceDetails,
          builder: (context, state) =>
              PracticeDetailsScreen(practiceId: state.pathParameters['id']!),
        ),
        GoRoute(
          path: AppRoutes.practiceEdit,
          onExit: confirmLeaveForm,
          builder: (context, state) =>
              PracticeFormScreen(practiceId: state.pathParameters['id']!),
        ),
        GoRoute(
          path: AppRoutes.practiceTasks,
          builder: (context, state) =>
              PracticeTasksScreen(practiceId: state.pathParameters['id']!),
        ),
        // '/tasks/new' must stay above '/tasks/:taskId'.
        GoRoute(
          path: AppRoutes.practiceTaskNew,
          onExit: confirmLeaveForm,
          builder: (context, state) =>
              TaskFormScreen(practiceId: state.pathParameters['id']!),
        ),
        GoRoute(
          path: AppRoutes.practiceTaskDetails,
          builder: (context, state) => TaskDetailsScreen(
            practiceId: state.pathParameters['id']!,
            taskId: state.pathParameters['taskId']!,
          ),
        ),
        GoRoute(
          path: AppRoutes.practiceTaskEdit,
          onExit: confirmLeaveForm,
          builder: (context, state) => TaskFormScreen(
            practiceId: state.pathParameters['id']!,
            taskId: state.pathParameters['taskId']!,
          ),
        ),
        GoRoute(
          path: AppRoutes.practiceDiary,
          builder: (context, state) =>
              PracticeDiaryScreen(practiceId: state.pathParameters['id']!),
        ),
        // '/diary/new' must stay above '/diary/:entryId'.
        GoRoute(
          path: AppRoutes.practiceDiaryNew,
          onExit: confirmLeaveForm,
          builder: (context, state) =>
              DiaryFormScreen(practiceId: state.pathParameters['id']!),
        ),
        GoRoute(
          path: AppRoutes.practiceDiaryEntry,
          builder: (context, state) => DiaryEntryScreen(
            practiceId: state.pathParameters['id']!,
            entryId: state.pathParameters['entryId']!,
          ),
        ),
        GoRoute(
          path: AppRoutes.practiceDiaryEntryEdit,
          onExit: confirmLeaveForm,
          builder: (context, state) => DiaryFormScreen(
            practiceId: state.pathParameters['id']!,
            entryId: state.pathParameters['entryId']!,
          ),
        ),
        GoRoute(
          path: AppRoutes.skills,
          builder: (context, state) => const SkillsScreen(),
        ),
        // '/skills/new' must stay above '/skills/:skillId'.
        GoRoute(
          path: AppRoutes.skillNew,
          onExit: confirmLeaveForm,
          builder: (context, state) => SkillFormScreen(
            practiceId: state.uri.queryParameters['practiceId'],
          ),
        ),
        GoRoute(
          path: AppRoutes.skillDetails,
          builder: (context, state) =>
              SkillDetailsScreen(skillId: state.pathParameters['skillId']!),
        ),
        GoRoute(
          path: AppRoutes.skillEdit,
          onExit: confirmLeaveForm,
          builder: (context, state) => SkillFormScreen(
            skillId: state.pathParameters['skillId']!,
            practiceId: state.uri.queryParameters['practiceId'],
          ),
        ),
        GoRoute(
          path: AppRoutes.profile,
          builder: (context, state) => const ProfileScreen(),
        ),
        GoRoute(
          path: AppRoutes.profileEdit,
          onExit: confirmLeaveForm,
          builder: (context, state) => const EditProfileScreen(),
        ),
        GoRoute(
          path: AppRoutes.changePassword,
          builder: (context, state) => const ChangePasswordScreen(),
        ),
      ],
    ),
  ],
);
