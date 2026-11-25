abstract final class AppRoutes {
  // Авторизація
  static const login = '/login';
  static const register = '/register';
  static const forgotPassword = '/forgot-password';

  // Практики
  static const practices = '/practices';
  static const practiceDetails = '/practices/:id';
  static String practiceDetailsPath(String id) => '/practices/$id';
  static const practiceNew = '/practices/new';
  static const practiceEdit = '/practices/:id/edit';
  static String practiceEditPath(String id) => '/practices/$id/edit';

  // Завдання практики
  static const practiceTasks = '/practices/:id/tasks';
  static String practiceTasksPath(String id) => '/practices/$id/tasks';
  static const practiceTaskNew = '/practices/:id/tasks/new';
  static String practiceTaskNewPath(String id) => '/practices/$id/tasks/new';
  static const practiceTaskDetails = '/practices/:id/tasks/:taskId';
  static String practiceTaskPath(String id, String taskId) =>
      '/practices/$id/tasks/$taskId';
  static const practiceTaskEdit = '/practices/:id/tasks/:taskId/edit';
  static String practiceTaskEditPath(String id, String taskId) =>
      '/practices/$id/tasks/$taskId/edit';

  // Щоденник практики
  static const practiceDiary = '/practices/:id/diary';
  static String practiceDiaryPath(String id) => '/practices/$id/diary';
  static const practiceDiaryNew = '/practices/:id/diary/new';
  static String practiceDiaryNewPath(String id) => '/practices/$id/diary/new';
  static const practiceDiaryEntry = '/practices/:id/diary/:entryId';
  static String practiceDiaryEntryPath(String id, String entryId) =>
      '/practices/$id/diary/$entryId';
  static const practiceDiaryEntryEdit = '/practices/:id/diary/:entryId/edit';
  static String practiceDiaryEntryEditPath(String id, String entryId) =>
      '/practices/$id/diary/$entryId/edit';
  static const skills = '/skills';
  static const skillNew = '/skills/new';
  static const skillDetails = '/skills/:skillId';
  static const skillEdit = '/skills/:skillId/edit';

  /// [practiceId] is set when the form is opened from a practice page: the
  /// new skill is linked to that practice and the user returns to it.
  static String skillNewPath({String? practiceId}) => practiceId == null
      ? '/skills/new'
      : '/skills/new?practiceId=$practiceId';
  static String skillPath(String id) => '/skills/$id';
  static String skillEditPath(String id, {String? practiceId}) =>
      practiceId == null
          ? '/skills/$id/edit'
          : '/skills/$id/edit?practiceId=$practiceId';

  // Профіль
  static const profile = '/profile';
  static const profileEdit = '/profile/edit';
  static const changePassword = '/profile/password';
}
