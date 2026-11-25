import 'package:flutter_test/flutter_test.dart';
import 'package:practice_tracker/core/state/load_status.dart';
import 'package:practice_tracker/features/practices/data/data_failure.dart';
import 'package:practice_tracker/features/practices/data/mock_practice_repository.dart';
import 'package:practice_tracker/features/practices/data/models/practice_task.dart';
import 'package:practice_tracker/features/practices/data/practice_repository.dart';
import 'package:practice_tracker/features/practices/state/tasks_provider.dart';

/// Repository whose task loading always fails.
class _FailingRepository implements PracticeRepository {
  @override
  Future<List<PracticeTask>> getTasks(String practiceId, {TaskStatus? status}) {
    return Future.error(const DataFailure('Немає зв’язку із сервером.'));
  }

  @override
  dynamic noSuchMethod(Invocation invocation) {
    throw UnimplementedError('${invocation.memberName} is not used here');
  }
}

void main() {
  group('TasksProvider', () {
    late List<String> changedPractices;
    late TasksProvider provider;

    setUp(() {
      changedPractices = [];
      provider = TasksProvider(
        MockPracticeRepository(latency: Duration.zero),
        onChanged: changedPractices.add,
      );
    });

    test('is "loading" until tasks are loaded', () async {
      expect(provider.statusOf('1'), LoadStatus.loading);
      expect(provider.tasksOf('1'), isEmpty);

      await provider.load('1');

      expect(provider.statusOf('1'), LoadStatus.loaded);
      expect(provider.tasksOf('1').length, 6);
      expect(provider.tasksOf('2').length, 0);
    });

    test('shows an error when loading fails', () async {
      final failing = TasksProvider(_FailingRepository());
      await failing.load('1');

      expect(failing.statusOf('1'), LoadStatus.error);
      expect(failing.errorOf('1'), 'Немає зв’язку із сервером.');
    });

    test('adds a task and reports the change', () async {
      await provider.load('1');
      final task = await provider.add(practiceId: '1', title: 'Нове завдання');

      expect(task.status, TaskStatus.todo);
      expect(provider.tasksOf('1').length, 7);
      expect(provider.byId('1', task.id)?.title, 'Нове завдання');
      expect(changedPractices, ['1']);
    });

    test('changes the status of a task', () async {
      await provider.load('1');
      final task = provider.byId('1', 't5')!;
      await provider.update(task.copyWith(status: TaskStatus.done));

      expect(provider.byId('1', 't5')!.status, TaskStatus.done);
    });

    test('deletes a task', () async {
      await provider.load('1');
      final task = provider.byId('1', 't1')!;
      await provider.delete(task);

      expect(provider.byId('1', 't1'), isNull);
      expect(provider.tasksOf('1').length, 5);
      expect(changedPractices, ['1']);
    });
  });
}
