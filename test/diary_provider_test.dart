import 'package:flutter_test/flutter_test.dart';
import 'package:practice_tracker/core/state/load_status.dart';
import 'package:practice_tracker/features/practices/data/data_failure.dart';
import 'package:practice_tracker/features/practices/data/mock_practice_repository.dart';
import 'package:practice_tracker/features/practices/data/models/diary_entry.dart';
import 'package:practice_tracker/features/practices/data/practice_repository.dart';
import 'package:practice_tracker/features/practices/state/diary_provider.dart';

/// Repository whose diary loading always fails.
class _FailingRepository implements PracticeRepository {
  @override
  Future<List<DiaryEntry>> getDiaryEntries(String practiceId) {
    return Future.error(const DataFailure('Немає зв’язку із сервером.'));
  }

  @override
  dynamic noSuchMethod(Invocation invocation) {
    throw UnimplementedError('${invocation.memberName} is not used here');
  }
}

void main() {
  group('DiaryProvider', () {
    late List<String> changedPractices;
    late DiaryProvider provider;

    setUp(() {
      changedPractices = [];
      provider = DiaryProvider(
        MockPracticeRepository(latency: Duration.zero),
        onChanged: changedPractices.add,
      );
    });

    test('loads entries newest first and sums the hours', () async {
      expect(provider.statusOf('1'), LoadStatus.loading);

      await provider.load('1');

      expect(provider.statusOf('1'), LoadStatus.loaded);
      expect(provider.entriesOf('1').map((e) => e.id), ['d1', 'd2', 'd3']);
      expect(provider.totalHours('1'), 17);
    });

    test('shows an error when loading fails', () async {
      final failing = DiaryProvider(_FailingRepository());
      await failing.load('1');

      expect(failing.statusOf('1'), LoadStatus.error);
      expect(failing.errorOf('1'), 'Немає зв’язку із сервером.');
    });

    test('adds an entry, updates the total and reports the change', () async {
      await provider.load('1');
      final entry = await provider.add(
        practiceId: '1',
        date: DateTime(2026, 10, 7),
        hours: 3,
        text: 'Нова робота',
      );

      expect(provider.byId('1', entry.id)?.text, 'Нова робота');
      expect(provider.entriesOf('1').first.id, entry.id);
      expect(provider.totalHours('1'), 20);
      expect(changedPractices, ['1']);
    });

    test('rejects more than 24 hours per day and keeps the list', () async {
      await provider.load('1');

      await expectLater(
        provider.add(
          practiceId: '1',
          date: DateTime(2026, 10, 6), // already has 6 hours
          hours: 19,
          text: 'x',
        ),
        throwsA(isA<DataFailure>()),
      );
      expect(provider.entriesOf('1').length, 3);
      expect(changedPractices, isEmpty);
    });

    test('updates an entry', () async {
      await provider.load('1');
      final entry = provider.byId('1', 'd3')!;
      await provider.update(entry.copyWith(hours: 5));

      expect(provider.byId('1', 'd3')!.hours, 5);
      expect(provider.totalHours('1'), 18);
    });

    test('deletes an entry', () async {
      await provider.load('1');
      await provider.delete(provider.byId('1', 'd1')!);

      expect(provider.byId('1', 'd1'), isNull);
      expect(provider.totalHours('1'), 11);
      expect(changedPractices, ['1']);
    });
  });
}
