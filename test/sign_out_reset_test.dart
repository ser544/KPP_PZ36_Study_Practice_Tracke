import 'package:flutter_test/flutter_test.dart';
import 'package:practice_tracker/core/state/load_status.dart';
import 'package:practice_tracker/features/practices/data/mock_practice_repository.dart';
import 'package:practice_tracker/features/practices/state/diary_provider.dart';
import 'package:practice_tracker/features/practices/state/practices_provider.dart';
import 'package:practice_tracker/features/practices/state/tasks_provider.dart';

void main() {
  MockPracticeRepository repo() =>
      MockPracticeRepository(latency: Duration.zero);

  test('PracticesProvider.reset forgets stats and reloads the list', () async {
    final provider = PracticesProvider(repo());
    await provider.load();
    await provider.loadStats('1');
    expect(provider.statsOf('1'), isNotNull);

    await provider.reset();

    expect(provider.statsOf('1'), isNull);
    expect(provider.status, LoadStatus.loaded);
    expect(provider.practices.length, 2);
  });

  test('TasksProvider.clear forgets all tasks', () async {
    final provider = TasksProvider(repo());
    await provider.load('1');
    expect(provider.tasksOf('1'), isNotEmpty);

    provider.clear();

    expect(provider.tasksOf('1'), isEmpty);
    expect(provider.statusOf('1'), LoadStatus.loading);
  });

  test('DiaryProvider.clear forgets all entries', () async {
    final provider = DiaryProvider(repo());
    await provider.load('1');
    expect(provider.entriesOf('1'), isNotEmpty);

    provider.clear();

    expect(provider.entriesOf('1'), isEmpty);
    expect(provider.statusOf('1'), LoadStatus.loading);
  });
}
