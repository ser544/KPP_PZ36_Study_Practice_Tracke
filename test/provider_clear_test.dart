import 'package:flutter_test/flutter_test.dart';
import 'package:practice_tracker/core/state/load_status.dart';
import 'package:practice_tracker/features/practices/data/mock_practice_repository.dart';
import 'package:practice_tracker/features/practices/state/practices_provider.dart';
import 'package:practice_tracker/features/practices/state/skills_provider.dart';

void main() {
  MockPracticeRepository repo() =>
      MockPracticeRepository(latency: Duration.zero);

  test(
    'PracticesProvider.clear forgets the data and goes back to loading',
    () async {
      final provider = PracticesProvider(repo());
      await provider.load();
      await provider.loadStats('1');
      expect(provider.practices, isNotEmpty);

      provider.clear();

      expect(provider.practices, isEmpty);
      expect(provider.statsOf('1'), isNull);
      expect(provider.status, LoadStatus.loading);
    },
  );

  test(
    'SkillsProvider.clear forgets the data and goes back to loading',
    () async {
      final provider = SkillsProvider(repo());
      await provider.load();
      expect(provider.skills, isNotEmpty);

      provider.clear();

      expect(provider.skills, isEmpty);
      expect(provider.status, LoadStatus.loading);
    },
  );
}
