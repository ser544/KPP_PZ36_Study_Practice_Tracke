import 'dart:convert';

import '../../../core/storage/local_store.dart';
import '../../../core/utils/formatters.dart';
import 'data_failure.dart';
import 'models/diary_entry.dart';
import 'models/practice.dart';
import 'models/practice_task.dart';
import 'models/skill.dart';
import 'practice_repository.dart';
import 'practice_snapshot.dart';
import 'practice_stats.dart';

/// In-memory repository filled with hardcoded demo data.
///
/// Data lives only while the app is running. [latency] imitates a network
/// delay so that loading indicators can be shown; tests pass
/// `Duration.zero`. [clock] returns the current time and can be replaced in
/// tests to get a fixed "today".
///
/// With a [store] everything the user changes is also written to the device
/// and restored on the next start (see [PracticeSnapshot]).
class MockPracticeRepository implements PracticeRepository {
  MockPracticeRepository({
    this.latency = const Duration(milliseconds: 300),
    DateTime Function()? clock,
    LocalStore? store,
  })  : _clock = clock ?? DateTime.now,
        _store = store,
        _practices = _seedPractices(),
        _tasks = _seedTasks(),
        _diary = _seedDiary(),
        _skills = _seedSkills();

  final Duration latency;
  final DateTime Function() _clock;
  final LocalStore? _store;

  static const String storeKey = 'practice_tracker.data.v1';

  /// Loading of the saved data; started once, by the first operation.
  Future<void>? _loadedFromStore;

  final List<Practice> _practices;
  final List<PracticeTask> _tasks;
  final List<DiaryEntry> _diary;
  final List<Skill> _skills;

  int _nextId = 100;

  /// Today's date without the time part.
  @override
  DateTime get today => dateOnly(_clock());

  // ---------------------------------------------------------------- helpers

  Future<void> _delay() async {
    await (_loadedFromStore ??= _loadSnapshot());
    if (latency != Duration.zero) await Future<void>.delayed(latency);
  }

  Future<void> _loadSnapshot() async {
    final store = _store;
    if (store == null) return;

    final raw = await store.read(storeKey);
    if (raw == null) return;

    try {
      final snapshot =
          PracticeSnapshot.fromJson(jsonDecode(raw) as Map<String, dynamic>);
      _practices
        ..clear()
        ..addAll(snapshot.practices);
      _tasks
        ..clear()
        ..addAll(snapshot.tasks);
      _diary
        ..clear()
        ..addAll(snapshot.diary);
      _skills
        ..clear()
        ..addAll(snapshot.skills);
      _nextId = snapshot.nextId;
    } catch (_) {
      // Damaged data: keep the demo data, it is overwritten on the next save.
      await store.remove(storeKey);
    }
  }

  Future<void> _save() async {
    final store = _store;
    if (store == null) return;

    final snapshot = PracticeSnapshot(
      practices: _practices,
      tasks: _tasks,
      diary: _diary,
      skills: _skills,
      nextId: _nextId,
    );
    await store.write(storeKey, jsonEncode(snapshot.toJson()));
  }

  @override
  Future<void> clear() async {
    _practices
      ..clear()
      ..addAll(_seedPractices());
    _tasks
      ..clear()
      ..addAll(_seedTasks());
    _diary
      ..clear()
      ..addAll(_seedDiary());
    _skills
      ..clear()
      ..addAll(_seedSkills());
    _nextId = 100;
    await _store?.remove(storeKey);
  }

  String _newId(String prefix) => '$prefix${_nextId++}';

  Practice _requirePractice(String id) {
    for (final practice in _practices) {
      if (practice.id == id) return practice;
    }
    throw const DataFailure('Практику не знайдено.');
  }

  T _replace<T>(
    List<T> list,
    bool Function(T item) isTarget,
    T value,
    String notFoundMessage,
  ) {
    final index = list.indexWhere(isTarget);
    if (index == -1) throw DataFailure(notFoundMessage);
    list[index] = value;
    return value;
  }

  void _checkPeriod(DateTime start, DateTime end) {
    if (end.isBefore(start)) {
      throw const DataFailure(
        'Дата завершення не може бути раніше за дату початку.',
      );
    }
  }

  /// Rules for diary entries: hours in (0, 24], date inside the practice
  /// period, and no more than 24 hours per day in total. When an entry is
  /// edited, [excludeId] keeps it from being counted twice.
  void _checkDiaryEntry({
    required String practiceId,
    required DateTime date,
    required double hours,
    String? excludeId,
  }) {
    if (hours <= 0 || hours > 24) {
      throw const DataFailure('Кількість годин має бути більшою за 0 і не більшою за 24.');
    }
    if (!_requirePractice(practiceId).containsDate(date)) {
      throw const DataFailure('Дата запису має бути в межах періоду практики.');
    }
    final sameDay = _diary
        .where((e) => e.id != excludeId && daysBetween(e.date, date) == 0)
        .fold<double>(0, (sum, e) => sum + e.hours);
    if (sameDay + hours > 24 + 1e-9) {
      throw const DataFailure('Сума годин за одну дату не може перевищувати 24.');
    }
  }

  // -------------------------------------------------------------- practices

  @override
  Future<List<Practice>> getPractices() async {
    await _delay();
    final list = List<Practice>.of(_practices);
    list.sort((a, b) => b.startDate.compareTo(a.startDate));
    return list;
  }

  @override
  Future<Practice?> getPractice(String id) async {
    await _delay();
    for (final practice in _practices) {
      if (practice.id == id) return practice;
    }
    return null;
  }

  @override
  Future<Practice> addPractice({
    required String title,
    required String organization,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    await _delay();
    _checkPeriod(startDate, endDate);
    final practice = Practice(
      id: _newId('p'),
      title: title.trim(),
      organization: organization.trim(),
      startDate: startDate,
      endDate: endDate,
    );
    _practices.add(practice);
    await _save();
    return practice;
  }

  @override
  Future<Practice> updatePractice(Practice practice) async {
    await _delay();
    _checkPeriod(practice.startDate, practice.endDate);
    final saved = _replace(
      _practices,
      (p) => (p as Practice).id == practice.id,
      practice,
      'Практику не знайдено.',
    );
    await _save();
    return saved;
  }

  @override
  Future<void> deletePractice(String id) async {
    await _delay();
    _requirePractice(id);
    _practices.removeWhere((p) => p.id == id);
    _tasks.removeWhere((t) => t.practiceId == id);
    _diary.removeWhere((e) => e.practiceId == id);
    _skills.removeWhere((s) => s.practiceId == id);
    await _save();
  }

  @override
  Future<PracticeStats> getStats(String practiceId) async {
    await _delay();
    final practice = _requirePractice(practiceId);
    final tasks = _tasks.where((t) => t.practiceId == practiceId);
    final hours = _diary
        .where((e) => e.practiceId == practiceId)
        .fold<double>(0, (sum, e) => sum + e.hours);

    return PracticeStats(
      todo: tasks.where((t) => t.status == TaskStatus.todo).length,
      inProgress: tasks.where((t) => t.status == TaskStatus.inProgress).length,
      done: tasks.where((t) => t.status == TaskStatus.done).length,
      totalHours: (hours * 100).round() / 100,
      skillsCount: _skills.where((s) => s.practiceId == practiceId).length,
      daysLeft: practice.daysLeft(today),
    );
  }

  // ------------------------------------------------------------------ tasks

  @override
  Future<List<PracticeTask>> getTasks(
    String practiceId, {
    TaskStatus? status,
  }) async {
    await _delay();
    return _tasks
        .where((t) => t.practiceId == practiceId)
        .where((t) => status == null || t.status == status)
        .toList();
  }

  @override
  Future<PracticeTask?> getTask(String id) async {
    await _delay();
    for (final task in _tasks) {
      if (task.id == id) return task;
    }
    return null;
  }

  @override
  Future<PracticeTask> addTask({
    required String practiceId,
    required String title,
    String description = '',
    TaskStatus status = TaskStatus.todo,
  }) async {
    await _delay();
    _requirePractice(practiceId);
    final task = PracticeTask(
      id: _newId('t'),
      practiceId: practiceId,
      title: title.trim(),
      description: description.trim(),
      status: status,
    );
    _tasks.add(task);
    await _save();
    return task;
  }

  @override
  Future<PracticeTask> updateTask(PracticeTask task) async {
    await _delay();
    final saved = _replace(
      _tasks,
      (t) => (t as PracticeTask).id == task.id,
      task,
      'Завдання не знайдено.',
    );
    await _save();
    return saved;
  }

  @override
  Future<void> deleteTask(String id) async {
    await _delay();
    final before = _tasks.length;
    _tasks.removeWhere((t) => t.id == id);
    if (_tasks.length == before) {
      throw const DataFailure('Завдання не знайдено.');
    }
    await _save();
  }

  // ------------------------------------------------------------------ diary

  @override
  Future<List<DiaryEntry>> getDiaryEntries(String practiceId) async {
    await _delay();
    final list = _diary.where((e) => e.practiceId == practiceId).toList();
    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  @override
  Future<DiaryEntry?> getDiaryEntry(String id) async {
    await _delay();
    for (final entry in _diary) {
      if (entry.id == id) return entry;
    }
    return null;
  }

  @override
  Future<DiaryEntry> addDiaryEntry({
    required String practiceId,
    required DateTime date,
    required double hours,
    required String text,
  }) async {
    await _delay();
    _checkDiaryEntry(practiceId: practiceId, date: date, hours: hours);
    final entry = DiaryEntry(
      id: _newId('d'),
      practiceId: practiceId,
      date: date,
      hours: hours,
      text: text.trim(),
    );
    _diary.add(entry);
    await _save();
    return entry;
  }

  @override
  Future<DiaryEntry> updateDiaryEntry(DiaryEntry entry) async {
    await _delay();
    _checkDiaryEntry(
      practiceId: entry.practiceId,
      date: entry.date,
      hours: entry.hours,
      excludeId: entry.id,
    );
    final saved = _replace(
      _diary,
      (e) => (e as DiaryEntry).id == entry.id,
      entry,
      'Запис не знайдено.',
    );
    await _save();
    return saved;
  }

  @override
  Future<void> deleteDiaryEntry(String id) async {
    await _delay();
    final before = _diary.length;
    _diary.removeWhere((e) => e.id == id);
    if (_diary.length == before) {
      throw const DataFailure('Запис не знайдено.');
    }
    await _save();
  }

  // ----------------------------------------------------------------- skills

  @override
  Future<List<Skill>> getSkills({String? practiceId}) async {
    await _delay();
    return _skills
        .where((s) => practiceId == null || s.practiceId == practiceId)
        .toList();
  }

  @override
  Future<Skill?> getSkill(String id) async {
    await _delay();
    for (final skill in _skills) {
      if (skill.id == id) return skill;
    }
    return null;
  }

  @override
  Future<Skill> addSkill({
    String? practiceId,
    required String title,
    required String description,
  }) async {
    await _delay();
    if (practiceId != null) {
      _requirePractice(practiceId);
    }
    final skill = Skill(
      id: _newId('s'),
      practiceId: practiceId,
      title: title.trim(),
      description: description.trim(),
    );
    _skills.add(skill);
    await _save();
    return skill;
  }

  @override
  Future<Skill> updateSkill(Skill skill) async {
    await _delay();
    final saved = _replace(
      _skills,
      (s) => (s as Skill).id == skill.id,
      skill,
      'Навичку не знайдено.',
    );
    await _save();
    return saved;
  }

  @override
  Future<void> deleteSkill(String id) async {
    await _delay();
    final before = _skills.length;
    _skills.removeWhere((s) => s.id == id);
    if (_skills.length == before) {
      throw const DataFailure('Навичку не знайдено.');
    }
    await _save();
  }

  // -------------------------------------------------------------- demo data

  static List<Practice> _seedPractices() => [
        Practice(
          id: '1',
          title: 'Розробка вебзастосунку',
          organization: 'SoftServe · Програмна інженерія',
          startDate: DateTime(2026, 9, 21),
          endDate: DateTime(2026, 11, 30),
        ),
        Practice(
          id: '2',
          title: 'Ознайомча практика',
          organization: 'Кафедра програмного забезпечення',
          startDate: DateTime(2026, 6, 1),
          endDate: DateTime(2026, 6, 26),
        ),
      ];

  static List<PracticeTask> _seedTasks() => [
        const PracticeTask(
          id: 't1',
          practiceId: '1',
          title: 'Ознайомитися з вимогами',
          description:
              'Прочитати специфікацію вимог і уточнити основні сценарії '
              'роботи із застосунком.',
          status: TaskStatus.done,
        ),
        const PracticeTask(
          id: 't2',
          practiceId: '1',
          title: 'Налаштувати Flutter-проєкт',
          description:
              'Створити проєкт для вебплатформи, налаштувати структуру '
              'директорій і підключити навігацію.',
          status: TaskStatus.done,
        ),
        const PracticeTask(
          id: 't3',
          practiceId: '1',
          title: 'Реалізувати форму авторизації',
          description:
              'Створити форму входу з полями електронної пошти та пароля. '
              'Додати загальне повідомлення про помилку авторизації без '
              'уточнення конкретного поля.\n\n'
              'Перевірити переходи до реєстрації та відновлення пароля. '
              'Передбачити повідомлення про необхідність інтернету для '
              'першого входу та перегляд збережених даних у межах активної '
              'сесії.',
          status: TaskStatus.inProgress,
        ),
        const PracticeTask(
          id: 't4',
          practiceId: '1',
          title: 'Створити інтерфейс щоденника',
          description:
              'Зробити список записів, сторінку запису та форму створення '
              'й редагування.',
          status: TaskStatus.inProgress,
        ),
        const PracticeTask(
          id: 't5',
          practiceId: '1',
          title: 'Додати облік навичок',
          description:
              'Додати перегляд, створення й редагування навичок, '
              'здобутих під час практики.',
        ),
        const PracticeTask(
          id: 't6',
          practiceId: '1',
          title: 'Перевірити збереження даних',
          description:
              'Переконатися, що дані зберігаються й відображаються '
              'після перезапуску застосунку.',
        ),
        const PracticeTask(
          id: 't7',
          practiceId: '2',
          title: 'Пройти інструктаж',
          status: TaskStatus.done,
        ),
        const PracticeTask(
          id: 't8',
          practiceId: '2',
          title: 'Ознайомитися з навчальними матеріалами',
          status: TaskStatus.done,
        ),
        const PracticeTask(
          id: 't9',
          practiceId: '2',
          title: 'Налаштувати робоче середовище',
          status: TaskStatus.done,
        ),
        const PracticeTask(
          id: 't10',
          practiceId: '2',
          title: 'Підготувати звіт про практику',
          status: TaskStatus.done,
        ),
      ];

  static List<DiaryEntry> _seedDiary() => [
        DiaryEntry(
          id: 'd1',
          practiceId: '1',
          date: DateTime(2026, 10, 6),
          hours: 6,
          text:
              'Реалізував основну структуру форми авторизації у Flutter: '
              'поля електронної пошти та пароля, кнопку входу, переходи до '
              'реєстрації й відновлення доступу.\n\n'
              'Додав загальне повідомлення про помилку входу та перевірив '
              'відображення введених значень після невдалої спроби. '
              'Опрацював стан відсутності мережі та підказку про '
              'офлайн-перегляд зі збереженою сесією.',
        ),
        DiaryEntry(
          id: 'd2',
          practiceId: '1',
          date: DateTime(2026, 10, 5),
          hours: 7,
          text:
              'Налаштував Flutter-проєкт, структуру екранів і спільні '
              'Material-компоненти. Перевірив запуск вебверсії та '
              'збереження сесії.',
        ),
        DiaryEntry(
          id: 'd3',
          practiceId: '1',
          date: DateTime(2026, 10, 2),
          hours: 4,
          text:
              'Ознайомився з вимогами до застосунку. Уточнив сценарії '
              'обліку практики, завдань, щоденника та особистих навичок.',
        ),
        for (var i = 0; i < 5; i++)
          DiaryEntry(
            id: 'd${4 + i}',
            practiceId: '2',
            date: DateTime(2026, 6, 1 + i),
            hours: 8,
            text: 'Робота за планом ознайомчої практики, день ${i + 1}.',
          ),
      ];

  static List<Skill> _seedSkills() => [
        const Skill(
          id: 's1',
          practiceId: '1',
          title: 'Flutter та Material-віджети',
          description:
              'Створив структуру вебзастосунку у Flutter та спільні '
              'Material-віджети для форм і навігації. Реалізував поля '
              'введення, кнопки й повідомлення про помилки на екрані '
              'авторизації. Навчився узгоджувати компоненти та стани '
              'в межах єдиної теми.',
        ),
        const Skill(
          id: 's2',
          practiceId: '1',
          title: 'Валідація форм',
          description:
              'Опрацював перевірку електронної пошти та підтвердження '
              'пароля. Додав зрозумілі повідомлення про помилки зі '
              'збереженням введених користувачем значень.',
        ),
        const Skill(
          id: 's3',
          practiceId: '1',
          title: 'Робота з вимогами',
          description:
              'Проаналізував вимоги до обліку практики, завдань, '
              'щоденника й навичок. Описав основні сценарії та '
              'відокремив потрібні можливості від зайвих.',
        ),
      ];
}
