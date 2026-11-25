import 'package:flutter_test/flutter_test.dart';
import 'package:practice_tracker/core/storage/local_store.dart';
import 'package:practice_tracker/features/practices/data/mock_practice_repository.dart';

MockPracticeRepository _repo(LocalStore store) {
  return MockPracticeRepository(latency: Duration.zero, store: store);
}

void main() {
  group('saving data on the device', () {
    late MemoryLocalStore store;

    setUp(() {
      store = MemoryLocalStore();
    });

    test('data survives a restart of the app', () async {
      final first = _repo(store);
      final created = await first.addPractice(
        title: 'Нова практика',
        organization: 'База',
        startDate: DateTime(2026, 12, 1),
        endDate: DateTime(2026, 12, 20),
      );
      await first.addTask(practiceId: created.id, title: 'Завдання');

      // A new repository with the same storage imitates a restart.
      final second = _repo(store);
      final practices = await second.getPractices();

      expect(practices.length, 3);
      expect(practices.any((p) => p.id == created.id), isTrue);
      expect((await second.getTasks(created.id)).length, 1);
    });

    test('ids of new records stay unique after a restart', () async {
      final first = _repo(store);
      final a = await first.addSkill(title: 'А', description: 'а');

      final second = _repo(store);
      final b = await second.addSkill(title: 'Б', description: 'б');

      expect(b.id, isNot(a.id));
    });

    test('changes and deletions are saved too', () async {
      final first = _repo(store);
      final task = (await first.getTask('t5'))!;
      await first.updateTask(task.copyWith(title: 'Інша назва'));
      await first.deleteDiaryEntry('d3');

      final second = _repo(store);
      expect((await second.getTask('t5'))!.title, 'Інша назва');
      expect(await second.getDiaryEntry('d3'), isNull);
    });

    test('clear removes saved data and restores the demo data', () async {
      final first = _repo(store);
      await first.deletePractice('1');
      await first.clear();

      expect((await first.getPractices()).length, 2);
      expect(await store.read(MockPracticeRepository.storeKey), isNull);

      final second = _repo(store);
      expect((await second.getPractices()).length, 2);
    });

    test('damaged saved data is replaced by the demo data', () async {
      await store.write(MockPracticeRepository.storeKey, '{broken');

      final repo = _repo(store);
      expect((await repo.getPractices()).length, 2);
      expect(await store.read(MockPracticeRepository.storeKey), isNull);
    });
  });
}
