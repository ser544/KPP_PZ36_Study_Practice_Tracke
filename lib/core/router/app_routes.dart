abstract final class AppRoutes {
  static const login = '/login';
  static const register = '/register';
  static const forgotPassword = '/forgot-password';
  static const resetPassword = '/reset-password';

  static const practices = '/practices';
  static const practiceDetails = '/practices/:id';
  static String practiceDetailsPath(String id) => '/practices/$id';
  static const skills = '/skills';

  static const profile = '/profile';
  static const profileEdit = '/profile/edit';
  static const changePassword = '/profile/password';
}
