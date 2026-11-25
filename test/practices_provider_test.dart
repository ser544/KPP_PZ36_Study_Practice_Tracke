import 'package:flutter_test/flutter_test.dart';
import 'package:practice_tracker/core/state/load_status.dart';
import 'package:practice_tracker/features/practices/data/data_failure.dart';
import 'package:practice_tracker/features/practices/data/mock_practice_repository.dart';
import 'package:practice_tracker/features/practices/data/models/practice.dart';
import 'package:practice_tracker/features/practices/data/practice_repository.dart';
import 'package:practice_tracker/features/practices/state/practices_provider.dart';
import 'package:practice_tracker/features/practices/state/skills_provider.dart';

/// Repository whose list loading always fails.
class _FailingRepository implements PracticeRepository {
  @override
  Future<List<Practice>> getPractices() {
    return Future.error(const DataFailure('Немає зв’язку із сервером.'));
  }

  @override
  dynamic noSuchMethod(Invocation invocation) {
    throw UnimplementedError('${invocation.memberName} is not used here');
  }
}

void main() {
  group('PracticesProvider', () {
    late PracticesProvider provider;

    setUp(() {
      provider = PracticesProvider(
        MockPracticeRepository(latency: Duration.zero),
      );
    });

    test('goes from loading to loaded and notifies listeners', () async {
      expect(provider.status, LoadStatus.loading);

      var notifications = 0;
      provider.addListener(() => notifications++);
      await provider.load();

      expect(provider.status, LoadStatus.loaded);
      expect(provider.practices.length, 2);
      expect(notifications, greaterThanOrEqualTo(2));
    });

    test('shows an error when loading fails', () async {
      final failing = PracticesProvider(_FailingRepository());
      await failing.load();

      expect(failing.status, LoadStatus.error);
      expect(failing.error, 'Немає зв’язку із сервером.');
    });

    test('adds a practice and keeps the list sorted', () async {
      await provider.load();
      final created = await provider.add(
        title: 'Нова практика',
        organization: 'База',
        startDate: DateTime(2026, 11, 1),
        endDate: DateTime(2026, 11, 30),
      );

      expect(provider.practices.length, 3);
      expect(provider.practices.first.id, created.id);
      expect(provider.byId(created.id)?.title, 'Нова практика');
    });

    test('rejects a practice that ends before it starts', () async {
      await provider.load();

      await expectLater(
        provider.add(
          title: 'Тест',
          organization: 'База',
          startDate: DateTime(2026, 11, 10),
          endDate: DateTime(2026, 11, 1),
        ),
        throwsA(isA<DataFailure>()),
      );
      expect(provider.practices.length, 2);
    });

    test('updates a practice', () async {
      await provider.load();
      final first = provider.byId('1')!;
      await provider.update(first.copyWith(title: 'Нова назва'));

      expect(provider.byId('1')!.title, 'Нова назва');
    });

    test('deletes a practice', () async {
      await provider.load();
      await provider.delete('1');

      expect(provider.byId('1'), isNull);
      expect(provider.practices.length, 1);
    });

    test('loads overview stats', () async {
      expect(provider.statsOf('1'), isNull);
      await provider.loadStats('1');

      expect(provider.statsOf('1')!.progressPercent, 33);
    });
  });

  group('SkillsProvider', () {
    test('loads skills and filters them by practice', () async {
      final provider = SkillsProvider(
        MockPracticeRepository(latency: Duration.zero),
      );
      await provider.load();

      expect(provider.status, LoadStatus.loaded);
      expect(provider.skills.length, 3);
      expect(provider.forPractice('1').length, 3);
      expect(provider.forPractice('2'), isEmpty);
    });
  });
}
