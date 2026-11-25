import 'package:flutter_test/flutter_test.dart';
import 'package:practice_tracker/core/state/load_status.dart';
import 'package:practice_tracker/features/practices/data/data_failure.dart';
import 'package:practice_tracker/features/practices/data/mock_practice_repository.dart';
import 'package:practice_tracker/features/practices/data/models/skill.dart';
import 'package:practice_tracker/features/practices/data/practice_repository.dart';
import 'package:practice_tracker/features/practices/state/skills_provider.dart';

/// Repository whose skill loading always fails.
class _FailingRepository implements PracticeRepository {
  @override
  Future<List<Skill>> getSkills({String? practiceId}) {
    return Future.error(const DataFailure('Немає зв’язку із сервером.'));
  }

  @override
  dynamic noSuchMethod(Invocation invocation) {
    throw UnimplementedError('${invocation.memberName} is not used here');
  }
}

void main() {
  group('SkillsProvider', () {
    late SkillsProvider provider;

    setUp(() async {
      provider = SkillsProvider(MockPracticeRepository(latency: Duration.zero));
      await provider.load();
    });

    test('loads skills and finds one by id', () {
      expect(provider.status, LoadStatus.loaded);
      expect(provider.skills.length, 3);
      expect(provider.byId('s2')?.title, 'Валідація форм');
      expect(provider.byId('nope'), isNull);
    });

    test('shows an error when loading fails', () async {
      final failing = SkillsProvider(_FailingRepository());
      await failing.load();

      expect(failing.status, LoadStatus.error);
      expect(failing.error, 'Немає зв’язку із сервером.');
    });

    test('adds a skill that is not linked to a practice', () async {
      final skill = await provider.add(title: 'Git', description: 'Гілки.');

      expect(skill.practiceId, isNull);
      expect(provider.skills.length, 4);
      expect(provider.forPractice('1').length, 3);
    });

    test('adds a skill to a practice', () async {
      await provider.add(
        practiceId: '2',
        title: 'Командна робота',
        description: 'Працював у команді.',
      );

      expect(provider.forPractice('2').length, 1);
      expect(provider.skills.length, 4);
    });

    test('does not add a skill to an unknown practice', () async {
      await expectLater(
        provider.add(practiceId: 'nope', title: 'Тест', description: 'Опис'),
        throwsA(isA<DataFailure>()),
      );
      expect(provider.skills.length, 3);
    });

    test('updates a skill and keeps its practice', () async {
      final skill = provider.byId('s1')!;
      await provider.update(skill.copyWith(title: 'Flutter'));

      expect(provider.byId('s1')!.title, 'Flutter');
      expect(provider.byId('s1')!.practiceId, '1');
    });

    test('deletes a skill', () async {
      await provider.delete('s3');

      expect(provider.byId('s3'), isNull);
      expect(provider.skills.length, 2);
    });
  });
}
