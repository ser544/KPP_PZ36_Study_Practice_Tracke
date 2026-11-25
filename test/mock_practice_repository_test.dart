import 'package:flutter_test/flutter_test.dart';
import 'package:practice_tracker/core/utils/formatters.dart';
import 'package:practice_tracker/features/practices/data/data_failure.dart';
import 'package:practice_tracker/features/practices/data/mock_practice_repository.dart';
import 'package:practice_tracker/features/practices/data/models/practice_task.dart';

void main() {
  group('MockPracticeRepository', () {
    late MockPracticeRepository repo;

    setUp(() {
      // A fixed "today", so the results do not depend on the real date.
      repo = MockPracticeRepository(
        latency: Duration.zero,
        clock: () => DateTime(2026, 11, 24, 15, 30),
      );
    });

    test('"today" is the clock date without the time', () {
      expect(repo.today, DateTime(2026, 11, 24));
    });

    test('returns practices, newest start date first', () async {
      final practices = await repo.getPractices();
      expect(practices.map((p) => p.id), ['1', '2']);
    });

    test('calculates overview stats of the first practice', () async {
      final stats = await repo.getStats('1');
      expect(stats.todo, 2);
      expect(stats.inProgress, 2);
      expect(stats.done, 2);
      expect(stats.progressPercent, 33);
      expect(stats.totalHours, 17);
      expect(stats.skillsCount, 3);
      expect(stats.daysLeft, 6); // from 24.11.2026 to 30.11.2026
    });

    test('filters tasks by status', () async {
      final done = await repo.getTasks('1', status: TaskStatus.done);
      expect(done.length, 2);
      final all = await repo.getTasks('1');
      expect(all.length, 6);
    });

    test('new task starts as "todo" and changes the stats', () async {
      final task = await repo.addTask(practiceId: '1', title: 'Нове завдання');
      expect(task.status, TaskStatus.todo);

      final stats = await repo.getStats('1');
      expect(stats.todo, 3);
      expect(stats.totalTasks, 7);
    });

    test('changing task status updates progress', () async {
      final task = (await repo.getTask('t5'))!;
      await repo.updateTask(task.copyWith(status: TaskStatus.done));

      final stats = await repo.getStats('1');
      expect(stats.done, 3);
      expect(stats.progressPercent, 50);
    });

    test('deleting a practice removes everything linked to it', () async {
      await repo.deletePractice('1');

      expect(await repo.getPractice('1'), isNull);
      expect(await repo.getTasks('1'), isEmpty);
      expect(await repo.getDiaryEntries('1'), isEmpty);
      expect(await repo.getSkills(), isEmpty);
    });

    test('diary entries are sorted newest first', () async {
      final entries = await repo.getDiaryEntries('1');
      expect(entries.map((e) => e.id), ['d1', 'd2', 'd3']);
    });

    test('does not allow more than 24 hours per day', () async {
      final day = DateTime(2026, 10, 6); // already has 6 hours

      await expectLater(
        repo.addDiaryEntry(practiceId: '1', date: day, hours: 19, text: 'x'),
        throwsA(isA<DataFailure>()),
      );

      final ok = await repo.addDiaryEntry(
        practiceId: '1',
        date: day,
        hours: 18,
        text: 'x',
      );
      expect(ok.hours, 18);
    });

    test('editing an entry does not count it twice', () async {
      final entry = (await repo.getDiaryEntry('d1'))!;
      final updated = await repo.updateDiaryEntry(entry.copyWith(hours: 24));
      expect(updated.hours, 24);
    });

    test('rejects a diary date outside the practice period', () async {
      await expectLater(
        repo.addDiaryEntry(
          practiceId: '1',
          date: DateTime(2026, 12, 1),
          hours: 2,
          text: 'x',
        ),
        throwsA(isA<DataFailure>()),
      );
    });

    test('rejects a practice that ends before it starts', () async {
      await expectLater(
        repo.addPractice(
          title: 'Тест',
          organization: 'База',
          startDate: DateTime(2026, 10, 10),
          endDate: DateTime(2026, 10, 1),
        ),
        throwsA(isA<DataFailure>()),
      );
    });
  });

  group('formatters', () {
    test('formats and parses dates', () {
      expect(formatDate(DateTime(2026, 10, 6)), '06.10.2026');
      expect(formatDateLong(DateTime(2026, 10, 6)), '06 жовтня 2026');
      expect(parseDate('06.10.2026'), DateTime(2026, 10, 6));
      expect(parseDate('31.02.2026'), isNull);
      expect(parseDate('abc'), isNull);
    });

    test('chooses the right plural form of days', () {
      expect(formatDays(1), '1 день');
      expect(formatDays(2), '2 дні');
      expect(formatDays(5), '5 днів');
      expect(formatDays(11), '11 днів');
      expect(formatDays(21), '21 день');
      expect(formatDays(24), '24 дні');
    });

    test('formats hours', () {
      expect(formatHours(17), '17 год');
      expect(formatHours(1.5), '1,5 год');
    });

    test('counts days between dates regardless of daylight saving time', () {
      expect(daysBetween(DateTime(2026, 10, 6), DateTime(2026, 10, 30)), 24);
      expect(daysBetween(DateTime(2026, 3, 20), DateTime(2026, 4, 3)), 14);
    });
  });
}
