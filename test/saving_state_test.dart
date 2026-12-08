import 'package:flutter_test/flutter_test.dart';
import 'package:practice_tracker/features/practices/data/mock_practice_repository.dart';
import 'package:practice_tracker/features/practices/data/models/practice_task.dart';
import 'package:practice_tracker/features/practices/state/diary_provider.dart';
import 'package:practice_tracker/features/practices/state/practices_provider.dart';
import 'package:practice_tracker/features/practices/state/skills_provider.dart';
import 'package:practice_tracker/features/practices/state/tasks_provider.dart';

MockPracticeRepository _repo() =>
    MockPracticeRepository(latency: Duration.zero);

void main() {
  group('TasksProvider.save', () {
    late TasksProvider provider;

    setUp(() async {
      provider = TasksProvider(_repo());
      await provider.load('1');
    });

    test('creates a task and goes through the "saving" state', () async {
      final states = <bool>[];
      provider.addListener(() => states.add(provider.isSaving));

      final saved = await provider.save(
        practiceId: '1',
        title: 'Нове завдання',
        description: '',
        status: TaskStatus.todo,
      );

      expect(saved, isNotNull);
      expect(saved!.title, 'Нове завдання');
      expect(provider.saveError, isNull);
      expect(provider.isSaving, isFalse);
      expect(states.first, isTrue);
      expect(states.last, isFalse);
      expect(provider.tasksOf('1').length, 7);
    });

    test('edits an existing task', () async {
      final saved = await provider.save(
        existing: provider.byId('1', 't5'),
        practiceId: '1',
        title: '  Інша назва  ',
        description: 'Опис',
        status: TaskStatus.done,
      );

      expect(saved!.title, 'Інша назва');
      expect(provider.byId('1', 't5')!.status, TaskStatus.done);
    });

    test('keeps the error message when saving fails', () async {
      final saved = await provider.save(
        practiceId: 'nope',
        title: 'Завдання',
        description: '',
        status: TaskStatus.todo,
      );

      expect(saved, isNull);
      expect(provider.saveError, 'Практику не знайдено.');
      expect(provider.isSaving, isFalse);
    });

    test('clearSaveError and the next save remove the error', () async {
      await provider.save(
        practiceId: 'nope',
        title: 'Завдання',
        description: '',
        status: TaskStatus.todo,
      );
      provider.clearSaveError();
      expect(provider.saveError, isNull);

      await provider.save(
        practiceId: 'nope',
        title: 'Завдання',
        description: '',
        status: TaskStatus.todo,
      );
      expect(provider.saveError, isNotNull);

      await provider.save(
        practiceId: '1',
        title: 'Добре',
        description: '',
        status: TaskStatus.todo,
      );
      expect(provider.saveError, isNull);
    });
  });

  group('DiaryProvider.save', () {
    test('reports more than 24 hours per day', () async {
      final provider = DiaryProvider(_repo());
      await provider.load('1');

      final saved = await provider.save(
        practiceId: '1',
        date: DateTime(2026, 10, 6), // already has 6 hours
        hours: 19,
        text: 'x',
      );

      expect(saved, isNull);
      expect(
        provider.saveError,
        'Сума годин за одну дату не може перевищувати 24.',
      );
      expect(provider.entriesOf('1').length, 3);
    });

    test('creates and edits an entry', () async {
      final provider = DiaryProvider(_repo());
      await provider.load('1');

      final created = await provider.save(
        practiceId: '1',
        date: DateTime(2026, 10, 7),
        hours: 3,
        text: 'Нова робота',
      );
      expect(created, isNotNull);

      final edited = await provider.save(
        existing: created,
        practiceId: '1',
        date: DateTime(2026, 10, 7),
        hours: 4,
        text: 'Змінено',
      );
      expect(edited!.hours, 4);
      expect(provider.totalHours('1'), 21);
    });
  });

  group('PracticesProvider.save', () {
    test('creates a practice and returns it', () async {
      final provider = PracticesProvider(_repo());
      await provider.load();

      final saved = await provider.save(
        title: 'Нова практика',
        organization: 'База',
        startDate: DateTime(2026, 12, 1),
        endDate: DateTime(2026, 12, 20),
      );

      expect(saved, isNotNull);
      expect(provider.byId(saved!.id)?.title, 'Нова практика');
    });

    test('reports a period that ends before it starts', () async {
      final provider = PracticesProvider(_repo());
      await provider.load();

      final saved = await provider.save(
        title: 'Тест',
        organization: 'База',
        startDate: DateTime(2026, 12, 20),
        endDate: DateTime(2026, 12, 1),
      );

      expect(saved, isNull);
      expect(
        provider.saveError,
        'Дата завершення не може бути раніше за дату початку.',
      );
      expect(provider.practices.length, 2);
    });
  });

  group('SkillsProvider.save', () {
    test('creates and edits a skill', () async {
      final provider = SkillsProvider(_repo());
      await provider.load();

      final created = await provider.save(title: 'Git', description: 'Гілки.');
      expect(created!.practiceId, isNull);
      expect(provider.skills.length, 4);

      final edited = await provider.save(
        existing: created,
        title: 'Git і GitHub',
        description: 'Гілки та PR.',
      );
      expect(edited!.title, 'Git і GitHub');
      expect(provider.skills.length, 4);
    });

    test('reports an unknown practice', () async {
      final provider = SkillsProvider(_repo());
      await provider.load();

      final saved = await provider.save(
        practiceId: 'nope',
        title: 'Тест',
        description: 'Опис',
      );

      expect(saved, isNull);
      expect(provider.saveError, 'Практику не знайдено.');
    });
  });
}
