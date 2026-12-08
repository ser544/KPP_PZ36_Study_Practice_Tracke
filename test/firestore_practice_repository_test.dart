import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:practice_tracker/features/practices/data/data_failure.dart';
import 'package:practice_tracker/features/practices/data/firestore_practice_repository.dart';
import 'package:practice_tracker/features/practices/data/models/practice.dart';
import 'package:practice_tracker/features/practices/data/models/practice_task.dart';

FirestorePracticeRepository _repo(
  FakeFirebaseFirestore db, {
  String? uid = 'u1',
}) {
  return FirestorePracticeRepository(
    firestore: db,
    userId: () => uid,
    // A fixed "today", so the results do not depend on the real date.
    clock: () => DateTime(2026, 11, 24, 15, 30),
  );
}

/// A practice from 01.11.2026 to 30.11.2026.
Future<Practice> _addPractice(
  FirestorePracticeRepository repo, {
  String title = 'Практика',
}) {
  return repo.addPractice(
    title: title,
    organization: 'База',
    startDate: DateTime(2026, 11, 1),
    endDate: DateTime(2026, 11, 30),
  );
}

void main() {
  late FakeFirebaseFirestore db;
  late FirestorePracticeRepository repo;

  setUp(() {
    db = FakeFirebaseFirestore();
    repo = _repo(db);
  });

  group('practices', () {
    test('a practice is stored under users/{uid}/practices', () async {
      final practice = await _addPractice(repo);

      final doc = await db
          .collection('users')
          .doc('u1')
          .collection('practices')
          .doc(practice.id)
          .get();

      expect(doc.exists, isTrue);
      expect(doc.data()!['title'], 'Практика');
      expect(doc.data()!['organization'], 'База');
      expect(doc.data()!.containsKey('createdAt'), isTrue);

      final start = doc.data()!['startDate'] as Timestamp;
      expect(start.toDate().toUtc(), DateTime.utc(2026, 11, 1));
    });

    test('dates survive a round trip', () async {
      final practice = await _addPractice(repo);
      final read = await repo.getPractice(practice.id);

      expect(read!.startDate, DateTime(2026, 11, 1));
      expect(read.endDate, DateTime(2026, 11, 30));
    });

    test('practices are sorted by start date, newest first', () async {
      await repo.addPractice(
        title: 'Стара',
        organization: 'База',
        startDate: DateTime(2026, 6, 1),
        endDate: DateTime(2026, 6, 26),
      );
      await _addPractice(repo, title: 'Нова');

      final practices = await repo.getPractices();
      expect(practices.map((p) => p.title), ['Нова', 'Стара']);
    });

    test('rejects a practice that ends before it starts', () async {
      await expectLater(
        repo.addPractice(
          title: 'Тест',
          organization: 'База',
          startDate: DateTime(2026, 11, 10),
          endDate: DateTime(2026, 11, 1),
        ),
        throwsA(isA<DataFailure>()),
      );
    });

    test('updates a practice', () async {
      final practice = await _addPractice(repo);
      await repo.updatePractice(practice.copyWith(title: 'Нова назва'));

      expect((await repo.getPractice(practice.id))!.title, 'Нова назва');
    });

    test('needs a signed-in user', () async {
      final signedOut = _repo(db, uid: null);

      await expectLater(signedOut.getPractices(), throwsA(isA<DataFailure>()));
    });

    test('users do not see data of each other', () async {
      final a = _repo(db, uid: 'a');
      final b = _repo(db, uid: 'b');
      await _addPractice(a);

      expect(await b.getPractices(), isEmpty);
      expect((await a.getPractices()).length, 1);
    });

    test('deleting a practice removes its tasks, diary and skills', () async {
      final first = await _addPractice(repo, title: 'Перша');
      final second = await _addPractice(repo, title: 'Друга');
      for (final practice in [first, second]) {
        await repo.addTask(practiceId: practice.id, title: 'Завдання');
        await repo.addDiaryEntry(
          practiceId: practice.id,
          date: DateTime(2026, 11, 10),
          hours: 2,
          text: 'Робота',
        );
        await repo.addSkill(
          practiceId: practice.id,
          title: 'Навичка',
          description: 'Опис',
        );
      }

      await repo.deletePractice(first.id);

      expect(await repo.getPractice(first.id), isNull);
      expect(await repo.getTasks(first.id), isEmpty);
      expect(await repo.getDiaryEntries(first.id), isEmpty);
      expect(await repo.getSkills(practiceId: first.id), isEmpty);

      expect((await repo.getTasks(second.id)).length, 1);
      expect((await repo.getDiaryEntries(second.id)).length, 1);
      expect((await repo.getSkills(practiceId: second.id)).length, 1);
    });

    test('deleting an unknown practice fails', () async {
      await expectLater(
        repo.deletePractice('nope'),
        throwsA(isA<DataFailure>()),
      );
    });
  });

  group('tasks', () {
    test(
      'a new task is "todo" and can be filtered, changed, deleted',
      () async {
        final practice = await _addPractice(repo);
        final first = await repo.addTask(
          practiceId: practice.id,
          title: 'Перше',
        );
        final second = await repo.addTask(
          practiceId: practice.id,
          title: 'Друге',
        );

        expect(first.status, TaskStatus.todo);

        await repo.updateTask(second.copyWith(status: TaskStatus.done));

        final all = await repo.getTasks(practice.id);
        expect(all.map((t) => t.title).toSet(), {'Перше', 'Друге'});

        final done = await repo.getTasks(practice.id, status: TaskStatus.done);
        expect(done.single.title, 'Друге');

        await repo.deleteTask(first.id);
        expect(await repo.getTask(first.id), isNull);
      },
    );

    test('does not add a task to an unknown practice', () async {
      await expectLater(
        repo.addTask(practiceId: 'nope', title: 'Завдання'),
        throwsA(isA<DataFailure>()),
      );
    });
  });

  group('diary', () {
    test('entries are sorted newest first', () async {
      final practice = await _addPractice(repo);
      for (final day in [5, 20, 10]) {
        await repo.addDiaryEntry(
          practiceId: practice.id,
          date: DateTime(2026, 11, day),
          hours: 1,
          text: 'День $day',
        );
      }

      final entries = await repo.getDiaryEntries(practice.id);
      expect(entries.map((e) => e.date.day), [20, 10, 5]);
    });

    test('allows at most 24 hours per day and does not count an edited '
        'entry twice', () async {
      final practice = await _addPractice(repo);
      final day = DateTime(2026, 11, 10);

      final big = await repo.addDiaryEntry(
        practiceId: practice.id,
        date: day,
        hours: 20,
        text: 'Багато',
      );

      await expectLater(
        repo.addDiaryEntry(
          practiceId: practice.id,
          date: day,
          hours: 5,
          text: 'Забагато',
        ),
        throwsA(isA<DataFailure>()),
      );

      await repo.addDiaryEntry(
        practiceId: practice.id,
        date: day,
        hours: 4,
        text: 'Рівно 24',
      );

      await expectLater(
        repo.updateDiaryEntry(big.copyWith(hours: 21)),
        throwsA(isA<DataFailure>()),
      );
      final same = await repo.updateDiaryEntry(big.copyWith(hours: 20));
      expect(same.hours, 20);
    });

    test('rejects a date outside the practice period', () async {
      final practice = await _addPractice(repo);

      await expectLater(
        repo.addDiaryEntry(
          practiceId: practice.id,
          date: DateTime(2026, 12, 1),
          hours: 2,
          text: 'x',
        ),
        throwsA(isA<DataFailure>()),
      );
    });
  });

  group('skills', () {
    test('a skill can be linked to a practice or stand alone', () async {
      final practice = await _addPractice(repo);
      final linked = await repo.addSkill(
        practiceId: practice.id,
        title: 'Flutter',
        description: 'Опис',
      );
      await repo.addSkill(title: 'Git', description: 'Без практики');

      expect((await repo.getSkills()).length, 2);
      expect(
        (await repo.getSkills(practiceId: practice.id)).single.title,
        'Flutter',
      );

      await repo.updateSkill(linked.copyWith(title: 'Dart'));
      expect((await repo.getSkill(linked.id))!.title, 'Dart');

      await repo.deleteSkill(linked.id);
      expect(await repo.getSkill(linked.id), isNull);
    });

    test('does not add a skill to an unknown practice', () async {
      await expectLater(
        repo.addSkill(practiceId: 'nope', title: 'Тест', description: 'Опис'),
        throwsA(isA<DataFailure>()),
      );
    });
  });

  group('stats', () {
    test('are calculated from tasks, diary and skills', () async {
      final practice = await _addPractice(repo);
      await repo.addTask(practiceId: practice.id, title: 'А');
      final done = await repo.addTask(practiceId: practice.id, title: 'Б');
      await repo.updateTask(done.copyWith(status: TaskStatus.done));
      await repo.addDiaryEntry(
        practiceId: practice.id,
        date: DateTime(2026, 11, 10),
        hours: 3,
        text: 'x',
      );
      await repo.addDiaryEntry(
        practiceId: practice.id,
        date: DateTime(2026, 11, 11),
        hours: 2.5,
        text: 'y',
      );
      await repo.addSkill(
        practiceId: practice.id,
        title: 'Навичка',
        description: 'Опис',
      );

      final stats = await repo.getStats(practice.id);

      expect(stats.todo, 1);
      expect(stats.done, 1);
      expect(stats.progressPercent, 50);
      expect(stats.totalHours, 5.5);
      expect(stats.skillsCount, 1);
      expect(stats.daysLeft, 6); // from 24.11.2026 to 30.11.2026
    });

    test('"today" is the clock date without the time', () {
      expect(repo.today, DateTime(2026, 11, 24));
    });
  });
}
