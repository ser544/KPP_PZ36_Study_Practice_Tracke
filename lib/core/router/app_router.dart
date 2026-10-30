import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/forgot_password_screen.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/register_screen.dart';
import '../../features/auth/presentation/reset_password_screen.dart';
import '../../features/practices/presentation/practice_details_screen.dart';
import '../../features/practices/presentation/practices_list_screen.dart';
import '../../features/practices/presentation/skills_screen.dart';
import '../../features/profile/presentation/change_password_screen.dart';
import '../../features/profile/presentation/edit_profile_screen.dart';
import '../../features/profile/presentation/profile_screen.dart';
import '../layout/app_shell.dart';
import 'app_routes.dart';
import '../analytics/app_analytics.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: AppRoutes.login,
  observers: [AppAnalytics.observer],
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
    GoRoute(
      path: AppRoutes.resetPassword,
      builder: (context, state) => const ResetPasswordScreen(),
    ),

    ShellRoute(
      builder: (context, state, child) =>
          AppShell(currentPath: state.uri.path, child: child),
      routes: [
        GoRoute(
          path: AppRoutes.practices,
          builder: (context, state) => const PracticesListScreen(),
        ),
        GoRoute(
          path: AppRoutes.practiceDetails,
          builder: (context, state) => PracticeDetailsScreen(
            practiceId: state.pathParameters['id']!,
          ),
        ),
        GoRoute(
          path: AppRoutes.skills,
          builder: (context, state) => const SkillsScreen(),
        ),
        GoRoute(
          path: AppRoutes.profile,
          builder: (context, state) => const ProfileScreen(),
        ),
        GoRoute(
          path: AppRoutes.profileEdit,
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
