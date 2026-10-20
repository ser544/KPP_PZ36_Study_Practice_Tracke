/// Тимчасові hardcoded-дані (до підключення бекенду).

class Skill {
  const Skill({required this.title, required this.description});

  final String title;
  final String description;
}

class Practice {
  const Practice({
    required this.id,
    required this.title,
    required this.organization,
    required this.start,
    required this.end,
    required this.todo,
    required this.inProgress,
    required this.done,
    required this.totalHours,
    required this.daysLeft,
    required this.skills,
  });

  final String id;
  final String title;
  final String organization;
  final String start;
  final String end;
  final int todo;
  final int inProgress;
  final int done;
  final int totalHours;
  final int daysLeft;
  final List<Skill> skills;

  int get totalTasks => todo + inProgress + done;

  int get progressPercent =>
      totalTasks == 0 ? 0 : (done * 100 / totalTasks).round();

  String get period => '$start — $end';

  /// «1 день», «24 дні», «5 днів».
  String get daysLeftLabel {
    final mod100 = daysLeft % 100;
    final mod10 = daysLeft % 10;
    if (mod100 >= 11 && mod100 <= 14) return '$daysLeft днів';
    if (mod10 == 1) return '$daysLeft день';
    if (mod10 >= 2 && mod10 <= 4) return '$daysLeft дні';
    return '$daysLeft днів';
  }
}

abstract final class MockData {
  static const String asOfDate = '06.10.2026';

  static const List<Skill> skills = [
    Skill(
      title: 'Flutter та Material-віджети',
      description:
          'Створив структуру вебзастосунку у Flutter та спільні Material-віджети '
          'для форм і навігації. Реалізував поля введення, кнопки й повідомлення '
          'про помилки на екрані авторизації. Навчився узгоджувати компоненти '
          'та стани в межах єдиної теми.',
    ),
    Skill(
      title: 'Валідація форм',
      description:
          'Опрацював перевірку електронної пошти та підтвердження пароля. '
          'Додав зрозумілі повідомлення про помилки зі збереженням введених '
          'користувачем значень.',
    ),
    Skill(
      title: 'Робота з вимогами',
      description:
          'Проаналізував вимоги до обліку практики, завдань, щоденника й '
          'навичок. Описав основні сценарії та відокремив потрібні можливості '
          'від зайвих.',
    ),
  ];

  static const List<Practice> practices = [
    Practice(
      id: '1',
      title: 'Розробка вебзастосунку',
      organization: 'SoftServe · Програмна інженерія',
      start: '21.09.2026',
      end: '30.10.2026',
      todo: 2,
      inProgress: 2,
      done: 2,
      totalHours: 17,
      daysLeft: 24,
      skills: skills,
    ),
    Practice(
      id: '2',
      title: 'Ознайомча практика',
      organization: 'Кафедра програмного забезпечення',
      start: '01.06.2026',
      end: '26.06.2026',
      todo: 0,
      inProgress: 0,
      done: 4,
      totalHours: 40,
      daysLeft: 0,
      skills: [],
    ),
  ];

  static Practice? byId(String id) {
    for (final practice in practices) {
      if (practice.id == id) return practice;
    }
    return null;
  }
}
