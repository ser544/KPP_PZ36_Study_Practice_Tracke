/// Task progress state. The label is what the user sees in the UI.
enum TaskStatus {
  todo('До виконання'),
  inProgress('В процесі'),
  done('Виконано');

  const TaskStatus(this.label);

  final String label;
}

/// A task that belongs to one practice.
class PracticeTask {
  const PracticeTask({
    required this.id,
    required this.practiceId,
    required this.title,
    this.description = '',
    this.status = TaskStatus.todo,
  });

  final String id;
  final String practiceId;
  final String title;

  /// Optional detailed description.
  final String description;
  final TaskStatus status;

  PracticeTask copyWith({
    String? title,
    String? description,
    TaskStatus? status,
  }) {
    return PracticeTask(
      id: id,
      practiceId: practiceId,
      title: title ?? this.title,
      description: description ?? this.description,
      status: status ?? this.status,
    );
  }
}
