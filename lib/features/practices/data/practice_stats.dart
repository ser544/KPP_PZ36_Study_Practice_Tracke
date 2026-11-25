/// Numbers shown on the practice overview tab.
///
/// They are calculated from tasks, diary entries and skills, so nothing
/// has to be stored or kept in sync by hand.
class PracticeStats {
  const PracticeStats({
    required this.todo,
    required this.inProgress,
    required this.done,
    required this.totalHours,
    required this.skillsCount,
    required this.daysLeft,
  });

  final int todo;
  final int inProgress;
  final int done;
  final double totalHours;
  final int skillsCount;
  final int daysLeft;

  int get totalTasks => todo + inProgress + done;

  /// Share of completed tasks, 0–100.
  int get progressPercent =>
      totalTasks == 0 ? 0 : (done * 100 / totalTasks).round();
}
