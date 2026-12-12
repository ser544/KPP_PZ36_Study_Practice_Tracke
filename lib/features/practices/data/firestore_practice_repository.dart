import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../core/utils/formatters.dart';
import 'data_failure.dart';
import 'firestore_mappers.dart';
import 'models/diary_entry.dart';
import 'models/practice.dart';
import 'models/practice_task.dart';
import 'models/skill.dart';
import 'practice_repository.dart';
import 'practice_stats.dart';

/// [PracticeRepository] on top of Cloud Firestore.
///
/// Everything of a user lives under `users/{uid}`:
///
/// ```
/// users/{uid}/practices/{practiceId}
/// users/{uid}/tasks/{taskId}        (practiceId field)
/// users/{uid}/diary/{entryId}       (practiceId field)
/// users/{uid}/skills/{skillId}      (practiceId field, may be null)
/// ```
///
/// Security rules let a user read and write only their own `users/{uid}`.
/// Lists are sorted in the app, so no composite indexes are needed.
class FirestorePracticeRepository implements PracticeRepository {
  FirestorePracticeRepository({
    FirebaseFirestore? firestore,
    String? Function()? userId,
    DateTime Function()? clock,
    this.writeTimeout = const Duration(seconds: 10),
  }) : _db = firestore ?? FirebaseFirestore.instance,
       _userId = userId ?? (() => FirebaseAuth.instance.currentUser?.uid),
       _clock = clock ?? DateTime.now;

  /// A write stays pending while the device is offline. After this time the
  /// user is told that the change was not saved.
  final Duration writeTimeout;

  final FirebaseFirestore _db;
  final String? Function() _userId;
  final DateTime Function() _clock;

  @override
  DateTime get today => dateOnly(_clock());

  // ---------------------------------------------------------------- helpers

  CollectionReference<Map<String, dynamic>> _collection(String name) {
    final uid = _userId();
    if (uid == null) throw const DataFailure('Потрібно увійти в акаунт.');
    return _db.collection('users').doc(uid).collection(name);
  }

  /// Runs [action] and turns Firestore errors into `DataFailure`.
  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on FirebaseException catch (error) {
      throw DataFailure(_messageFor(error));
    } on TimeoutException {
      throw const DataFailure(
        'Немає відповіді від сервера. Перевірте підключення до інтернету.',
      );
    }
  }

  Future<void> _write(Future<void> Function() action) {
    return _guard(() => action().timeout(writeTimeout));
  }

  String _messageFor(FirebaseException error) {
    switch (error.code) {
      case 'permission-denied':
        return 'Немає доступу до даних. Увійдіть в акаунт ще раз.';
      case 'unauthenticated':
        return 'Потрібно увійти в акаунт.';
      case 'unavailable':
      case 'deadline-exceeded':
      case 'network-request-failed':
        return 'Немає підключення до інтернету. Спробуйте пізніше.';
      case 'not-found':
        return 'Запис не знайдено.';
      default:
        return 'Не вдалося виконати операцію. Спробуйте ще раз.';
    }
  }

  Future<Practice> _requirePractice(String id) async {
    final doc = await _guard(() => _collection('practices').doc(id).get());
    if (!doc.exists) throw const DataFailure('Практику не знайдено.');
    return practiceFromDoc(doc);
  }

  void _checkPeriod(DateTime start, DateTime end) {
    if (end.isBefore(start)) {
      throw const DataFailure(
        'Дата завершення не може бути раніше за дату початку.',
      );
    }
  }

  /// Same rules as in the mock repository: hours in (0, 24], date inside
  /// the practice period, at most 24 hours per day in total.
  Future<void> _checkDiaryEntry({
    required String practiceId,
    required DateTime date,
    required double hours,
    String? excludeId,
  }) async {
    if (hours <= 0 || hours > 24) {
      throw const DataFailure(
        'Кількість годин має бути більшою за 0 і не більшою за 24.',
      );
    }

    final practice = await _requirePractice(practiceId);
    if (!practice.containsDate(date)) {
      throw const DataFailure('Дата запису має бути в межах періоду практики.');
    }

    final sameDay = await _guard(
      () =>
          _collection('diary')
              .where('date', isEqualTo: dayToTimestamp(date))
              .get(),
    );
    final hoursThatDay = sameDay.docs
        .where((doc) => doc.id != excludeId)
        .fold<double>(
          0,
          (total, doc) => total + ((doc.data()['hours'] as num?)?.toDouble() ?? 0),
        );
    if (hoursThatDay + hours > 24 + 1e-9) {
      throw const DataFailure(
        'Сума годин за одну дату не може перевищувати 24.',
      );
    }
  }

  /// Documents sorted by the time they were created, oldest first.
  List<QueryDocumentSnapshot<Map<String, dynamic>>> _inCreationOrder(
    QuerySnapshot<Map<String, dynamic>> snapshot,
  ) {
    final docs = List.of(snapshot.docs);
    docs.sort((a, b) {
      final byTime = createdAtKey(a).compareTo(createdAtKey(b));
      return byTime != 0 ? byTime : a.id.compareTo(b.id);
    });
    return docs;
  }

  // -------------------------------------------------------------- practices

  @override
  Future<List<Practice>> getPractices() {
    return _guard(() async {
      final snapshot = await _collection('practices').get();
      final practices = snapshot.docs.map(practiceFromDoc).toList();
      practices.sort((a, b) => b.startDate.compareTo(a.startDate));
      return practices;
    });
  }

  @override
  Future<Practice?> getPractice(String id) {
    return _guard(() async {
      final doc = await _collection('practices').doc(id).get();
      return doc.exists ? practiceFromDoc(doc) : null;
    });
  }

  @override
  Future<Practice> addPractice({
    required String title,
    required String organization,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    _checkPeriod(startDate, endDate);
    final reference = _collection('practices').doc();
    final practice = Practice(
      id: reference.id,
      title: title.trim(),
      organization: organization.trim(),
      startDate: startDate,
      endDate: endDate,
    );
    await _write(
      () => reference.set({
        ...practiceToMap(practice),
        'createdAt': Timestamp.now(),
      }),
    );
    return practice;
  }

  @override
  Future<Practice> updatePractice(Practice practice) async {
    _checkPeriod(practice.startDate, practice.endDate);
    await _write(
      () =>
          _collection('practices')
              .doc(practice.id)
              .update(practiceToMap(practice)),
    );
    return practice;
  }

  @override
  Future<void> deletePractice(String id) async {
    final practiceReference = _collection('practices').doc(id);
    await _requirePractice(id);

    // Firestore does not delete related documents by itself.
    final references = <DocumentReference<Map<String, dynamic>>>[
      practiceReference,
    ];
    for (final name in const ['tasks', 'diary', 'skills']) {
      final related = await _guard(
        () => _collection(name).where('practiceId', isEqualTo: id).get(),
      );
      references.addAll(related.docs.map((doc) => doc.reference));
    }

    // A batch holds at most 500 operations.
    for (var start = 0; start < references.length; start += 400) {
      final batch = _db.batch();
      for (final reference in references.skip(start).take(400)) {
        batch.delete(reference);
      }
      await _write(batch.commit);
    }
  }

  @override
  Future<PracticeStats> getStats(String practiceId) {
    return _guard(() async {
      final practice = await _requirePractice(practiceId);

      final taskDocs = await _collection('tasks')
          .where('practiceId', isEqualTo: practiceId)
          .get();
      final diaryDocs = await _collection('diary')
          .where('practiceId', isEqualTo: practiceId)
          .get();
      final skillDocs = await _collection('skills')
          .where('practiceId', isEqualTo: practiceId)
          .get();

      final tasks = taskDocs.docs.map(taskFromDoc).toList();
      final hours = diaryDocs.docs
          .map(diaryFromDoc)
          .fold<double>(0, (total, entry) => total + entry.hours);

      return PracticeStats(
        todo: tasks.where((t) => t.status == TaskStatus.todo).length,
        inProgress: tasks
            .where((t) => t.status == TaskStatus.inProgress)
            .length,
        done: tasks.where((t) => t.status == TaskStatus.done).length,
        totalHours: (hours * 100).round() / 100,
        skillsCount: skillDocs.docs.length,
        daysLeft: practice.daysLeft(today),
      );
    });
  }

  // ------------------------------------------------------------------ tasks

  @override
  Future<List<PracticeTask>> getTasks(String practiceId, {TaskStatus? status}) {
    return _guard(() async {
      final snapshot = await _collection('tasks')
          .where('practiceId', isEqualTo: practiceId)
          .get();
      return _inCreationOrder(snapshot)
          .map(taskFromDoc)
          .where((task) => status == null || task.status == status)
          .toList();
    });
  }

  @override
  Future<PracticeTask?> getTask(String id) {
    return _guard(() async {
      final doc = await _collection('tasks').doc(id).get();
      return doc.exists ? taskFromDoc(doc) : null;
    });
  }

  @override
  Future<PracticeTask> addTask({
    required String practiceId,
    required String title,
    String description = '',
    TaskStatus status = TaskStatus.todo,
  }) async {
    await _requirePractice(practiceId);
    final reference = _collection('tasks').doc();
    final task = PracticeTask(
      id: reference.id,
      practiceId: practiceId,
      title: title.trim(),
      description: description.trim(),
      status: status,
    );
    await _write(
      () => reference.set({...taskToMap(task), 'createdAt': Timestamp.now()}),
    );
    return task;
  }

  @override
  Future<PracticeTask> updateTask(PracticeTask task) async {
    await _write(
      () => _collection('tasks').doc(task.id).update(taskToMap(task)),
    );
    return task;
  }

  @override
  Future<void> deleteTask(String id) {
    return _write(() => _collection('tasks').doc(id).delete());
  }

  // ------------------------------------------------------------------ diary

  @override
  Future<List<DiaryEntry>> getDiaryEntries(String practiceId) {
    return _guard(() async {
      final snapshot = await _collection('diary')
          .where('practiceId', isEqualTo: practiceId)
          .get();
      final entries = snapshot.docs.map(diaryFromDoc).toList();
      entries.sort((a, b) => b.date.compareTo(a.date));
      return entries;
    });
  }

  @override
  Future<DiaryEntry?> getDiaryEntry(String id) {
    return _guard(() async {
      final doc = await _collection('diary').doc(id).get();
      return doc.exists ? diaryFromDoc(doc) : null;
    });
  }

  @override
  Future<DiaryEntry> addDiaryEntry({
    required String practiceId,
    required DateTime date,
    required double hours,
    required String text,
  }) async {
    await _checkDiaryEntry(practiceId: practiceId, date: date, hours: hours);
    final reference = _collection('diary').doc();
    final entry = DiaryEntry(
      id: reference.id,
      practiceId: practiceId,
      date: date,
      hours: hours,
      text: text.trim(),
    );
    await _write(
      () => reference.set({...diaryToMap(entry), 'createdAt': Timestamp.now()}),
    );
    return entry;
  }

  @override
  Future<DiaryEntry> updateDiaryEntry(DiaryEntry entry) async {
    await _checkDiaryEntry(
      practiceId: entry.practiceId,
      date: entry.date,
      hours: entry.hours,
      excludeId: entry.id,
    );
    await _write(
      () => _collection('diary').doc(entry.id).update(diaryToMap(entry)),
    );
    return entry;
  }

  @override
  Future<void> deleteDiaryEntry(String id) {
    return _write(() => _collection('diary').doc(id).delete());
  }

  // ----------------------------------------------------------------- skills

  @override
  Future<List<Skill>> getSkills({String? practiceId}) {
    return _guard(() async {
      Query<Map<String, dynamic>> query = _collection('skills');
      if (practiceId != null) {
        query = query.where('practiceId', isEqualTo: practiceId);
      }
      final snapshot = await query.get();
      return _inCreationOrder(snapshot).map(skillFromDoc).toList();
    });
  }

  @override
  Future<Skill?> getSkill(String id) {
    return _guard(() async {
      final doc = await _collection('skills').doc(id).get();
      return doc.exists ? skillFromDoc(doc) : null;
    });
  }

  @override
  Future<Skill> addSkill({
    String? practiceId,
    required String title,
    required String description,
  }) async {
    if (practiceId != null) await _requirePractice(practiceId);
    final reference = _collection('skills').doc();
    final skill = Skill(
      id: reference.id,
      practiceId: practiceId,
      title: title.trim(),
      description: description.trim(),
    );
    await _write(
      () => reference.set({...skillToMap(skill), 'createdAt': Timestamp.now()}),
    );
    return skill;
  }

  @override
  Future<Skill> updateSkill(Skill skill) async {
    await _write(
      () => _collection('skills').doc(skill.id).update(skillToMap(skill)),
    );
    return skill;
  }

  @override
  Future<void> deleteSkill(String id) {
    return _write(() => _collection('skills').doc(id).delete());
  }

  /// Nothing to clear here: the data is in the cloud and every user sees only
  /// their own `users/{uid}`. After sign-out the providers forget it
  /// (see `SessionDataSync`).
  @override
  Future<void> clear() async {}
}
