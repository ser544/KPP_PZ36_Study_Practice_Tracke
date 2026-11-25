/// A diary record: what was done on a given day and how many hours it took.
class DiaryEntry {
  const DiaryEntry({
    required this.id,
    required this.practiceId,
    required this.date,
    required this.hours,
    required this.text,
  });

  final String id;
  final String practiceId;
  final DateTime date;
  final double hours;
  final String text;

  DiaryEntry copyWith({DateTime? date, double? hours, String? text}) {
    return DiaryEntry(
      id: id,
      practiceId: practiceId,
      date: date ?? this.date,
      hours: hours ?? this.hours,
      text: text ?? this.text,
    );
  }
}
