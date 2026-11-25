import 'models/diary_entry.dart';
import 'models/practice.dart';
import 'models/practice_task.dart';
import 'models/skill.dart';

/// Everything the user created, in a form that can be written to the
/// device as one JSON text and read back.
class PracticeSnapshot {
  const PracticeSnapshot({
    required this.practices,
    required this.tasks,
    required this.diary,
    required this.skills,
    required this.nextId,
  });

  final List<Practice> practices;
  final List<PracticeTask> tasks;
  final List<DiaryEntry> diary;
  final List<Skill> skills;

  /// Counter used to create ids of new records.
  final int nextId;

  Map<String, dynamic> toJson() {
    return {
      'practices': [
        for (final p in practices)
          {
            'id': p.id,
            'title': p.title,
            'organization': p.organization,
            'startDate': p.startDate.toIso8601String(),
            'endDate': p.endDate.toIso8601String(),
          },
      ],
      'tasks': [
        for (final t in tasks)
          {
            'id': t.id,
            'practiceId': t.practiceId,
            'title': t.title,
            'description': t.description,
            'status': t.status.name,
          },
      ],
      'diary': [
        for (final e in diary)
          {
            'id': e.id,
            'practiceId': e.practiceId,
            'date': e.date.toIso8601String(),
            'hours': e.hours,
            'text': e.text,
          },
      ],
      'skills': [
        for (final s in skills)
          {
            'id': s.id,
            'practiceId': s.practiceId,
            'title': s.title,
            'description': s.description,
          },
      ],
      'nextId': nextId,
    };
  }

  /// Throws if the JSON is damaged or has an unexpected shape.
  factory PracticeSnapshot.fromJson(Map<String, dynamic> json) {
    List<Map<String, dynamic>> items(String key) {
      return [
        for (final item in json[key] as List<dynamic>)
          item as Map<String, dynamic>,
      ];
    }

    return PracticeSnapshot(
      practices: [
        for (final m in items('practices'))
          Practice(
            id: m['id'] as String,
            title: m['title'] as String,
            organization: m['organization'] as String,
            startDate: DateTime.parse(m['startDate'] as String),
            endDate: DateTime.parse(m['endDate'] as String),
          ),
      ],
      tasks: [
        for (final m in items('tasks'))
          PracticeTask(
            id: m['id'] as String,
            practiceId: m['practiceId'] as String,
            title: m['title'] as String,
            description: m['description'] as String,
            status: TaskStatus.values.byName(m['status'] as String),
          ),
      ],
      diary: [
        for (final m in items('diary'))
          DiaryEntry(
            id: m['id'] as String,
            practiceId: m['practiceId'] as String,
            date: DateTime.parse(m['date'] as String),
            hours: (m['hours'] as num).toDouble(),
            text: m['text'] as String,
          ),
      ],
      skills: [
        for (final m in items('skills'))
          Skill(
            id: m['id'] as String,
            practiceId: m['practiceId'] as String?,
            title: m['title'] as String,
            description: m['description'] as String,
          ),
      ],
      nextId: json['nextId'] as int,
    );
  }
}
