import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:practice_tracker/features/practices/data/models/diary_entry.dart';
import 'package:practice_tracker/features/practices/data/models/practice.dart';
import 'package:practice_tracker/features/practices/data/models/practice_task.dart';
import 'package:practice_tracker/features/practices/data/models/skill.dart';
import 'package:practice_tracker/features/practices/data/practice_snapshot.dart';

void main() {
  test('snapshot survives a trip through JSON text', () {
    final original = PracticeSnapshot(
      practices: [
        Practice(
          id: 'p1',
          title: 'Практика',
          organization: 'База',
          startDate: DateTime(2026, 9, 21),
          endDate: DateTime(2026, 11, 30),
        ),
      ],
      tasks: const [
        PracticeTask(
          id: 't1',
          practiceId: 'p1',
          title: 'Завдання',
          description: 'Опис\n\nдругий абзац',
          status: TaskStatus.inProgress,
        ),
      ],
      diary: [
        DiaryEntry(
          id: 'd1',
          practiceId: 'p1',
          date: DateTime(2026, 10, 6),
          hours: 1.5,
          text: 'Робота',
        ),
      ],
      skills: const [
        Skill(id: 's1', practiceId: 'p1', title: 'Flutter', description: 'Ок'),
        Skill(id: 's2', title: 'Git', description: 'Без практики'),
      ],
      nextId: 105,
    );

    final text = jsonEncode(original.toJson());
    final restored = PracticeSnapshot.fromJson(
      jsonDecode(text) as Map<String, dynamic>,
    );

    expect(restored.nextId, 105);
    expect(restored.practices.single.title, 'Практика');
    expect(restored.practices.single.startDate, DateTime(2026, 9, 21));
    expect(restored.tasks.single.status, TaskStatus.inProgress);
    expect(restored.tasks.single.description, 'Опис\n\nдругий абзац');
    expect(restored.diary.single.hours, 1.5);
    expect(restored.diary.single.date, DateTime(2026, 10, 6));
    expect(restored.skills.length, 2);
    expect(restored.skills.last.practiceId, isNull);
  });

  test('fromJson throws on damaged data', () {
    expect(
      () => PracticeSnapshot.fromJson({'practices': 'oops'}),
      throwsA(anything),
    );
  });
}
