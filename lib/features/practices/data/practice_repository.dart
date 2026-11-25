import 'models/diary_entry.dart';
import 'models/practice.dart';
import 'models/practice_task.dart';
import 'models/skill.dart';
import 'practice_stats.dart';

/// Contract for working with practices, tasks, diary entries and skills.
///
/// State management (Provider) depends only on this interface, so the
/// hardcoded implementation can later be replaced by a real data source
/// without touching the screens.
///
/// Operations throw `DataFailure` with a user-readable message when a rule
/// is broken or a record does not exist.
abstract interface class PracticeRepository {
  /// The "current" date used for "days left" and as the default date of a
  /// new diary entry.
  DateTime get today;

  // Practices
  Future<List<Practice>> getPractices();
  Future<Practice?> getPractice(String id);
  Future<Practice> addPractice({
    required String title,
    required String organization,
    required DateTime startDate,
    required DateTime endDate,
  });
  Future<Practice> updatePractice(Practice practice);

  /// Deletes the practice together with its tasks, diary entries and skills.
  Future<void> deletePractice(String id);
  Future<PracticeStats> getStats(String practiceId);

  // Tasks
  Future<List<PracticeTask>> getTasks(String practiceId, {TaskStatus? status});
  Future<PracticeTask?> getTask(String id);
  Future<PracticeTask> addTask({
    required String practiceId,
    required String title,
    String description = '',
    TaskStatus status = TaskStatus.todo,
  });
  Future<PracticeTask> updateTask(PracticeTask task);
  Future<void> deleteTask(String id);

  // Diary
  /// Entries of the practice, newest first.
  Future<List<DiaryEntry>> getDiaryEntries(String practiceId);
  Future<DiaryEntry?> getDiaryEntry(String id);
  Future<DiaryEntry> addDiaryEntry({
    required String practiceId,
    required DateTime date,
    required double hours,
    required String text,
  });
  Future<DiaryEntry> updateDiaryEntry(DiaryEntry entry);
  Future<void> deleteDiaryEntry(String id);

  // Skills
  /// Skills of one practice, or all skills when [practiceId] is `null`.
  Future<List<Skill>> getSkills({String? practiceId});
  Future<Skill?> getSkill(String id);
  Future<Skill> addSkill({
    String? practiceId,
    required String title,
    required String description,
  });
  Future<Skill> updateSkill(Skill skill);
  Future<void> deleteSkill(String id);

  /// Removes everything stored on the device and restores the demo data.
  /// Called when the user signs out.
  Future<void> clear();
}
