import 'package:flutter/foundation.dart';

import '../../../core/state/load_status.dart';
import '../data/models/practice_task.dart';
import '../data/practice_repository.dart';
import 'failure_message.dart';
import 'saving_state.dart';

/// App state for tasks. Tasks are kept per practice, so every practice has
/// its own list, loading status and error.
class TasksProvider extends ChangeNotifier with SavingState {
  TasksProvider(this._repository, {this.onChanged});

  final PracticeRepository _repository;

  /// Called after tasks of a practice were changed (progress must refresh).
  final void Function(String practiceId)? onChanged;

  final Map<String, List<PracticeTask>> _tasks = {};
  final Map<String, LoadStatus> _status = {};
  final Map<String, String> _errors = {};

  /// Loading state of the practice's tasks; "loading" until [load] is called.
  LoadStatus statusOf(String practiceId) =>
      _status[practiceId] ?? LoadStatus.loading;

  String? errorOf(String practiceId) => _errors[practiceId];

  List<PracticeTask> tasksOf(String practiceId) =>
      _tasks[practiceId] ?? const [];

  PracticeTask? byId(String practiceId, String taskId) {
    for (final task in tasksOf(practiceId)) {
      if (task.id == taskId) return task;
    }
    return null;
  }

  /// Loads the tasks. The loading state is shown only the first time; when
  /// tasks are already cached they are refreshed silently.
  Future<void> load(String practiceId) async {
    if (!_tasks.containsKey(practiceId)) {
      _status[practiceId] = LoadStatus.loading;
      _errors.remove(practiceId);
      notifyListeners();
    }

    try {
      _tasks[practiceId] = await _repository.getTasks(practiceId);
      _status[practiceId] = LoadStatus.loaded;
      _errors.remove(practiceId);
    } catch (error) {
      _status[practiceId] = LoadStatus.error;
      _errors[practiceId] = failureMessage(
        error,
        fallback: 'Не вдалося завантажити завдання. Спробуйте ще раз.',
      );
    }
    notifyListeners();
  }

  Future<PracticeTask> add({
    required String practiceId,
    required String title,
    String description = '',
    TaskStatus status = TaskStatus.todo,
  }) async {
    final task = await _repository.addTask(
      practiceId: practiceId,
      title: title,
      description: description,
      status: status,
    );
    await _refresh(practiceId);
    return task;
  }

  Future<PracticeTask> update(PracticeTask task) async {
    final saved = await _repository.updateTask(task);
    await _refresh(task.practiceId);
    return saved;
  }

  Future<void> delete(PracticeTask task) async {
    await _repository.deleteTask(task.id);
    await _refresh(task.practiceId);
  }

  /// Creates a task, or updates [existing]. Returns the saved task, or
  /// `null` when saving failed (see [saveError]).
  Future<PracticeTask?> save({
    PracticeTask? existing,
    required String practiceId,
    required String title,
    required String description,
    required TaskStatus status,
  }) {
    return runSave(
      () => existing == null
          ? add(
              practiceId: practiceId,
              title: title,
              description: description,
              status: status,
            )
          : update(
              existing.copyWith(
                title: title.trim(),
                description: description.trim(),
                status: status,
              ),
            ),
      fallback: 'Не вдалося зберегти завдання. Спробуйте ще раз.',
    );
  }

  /// Forgets everything (after sign-out).
  void clear() {
    _tasks.clear();
    _status.clear();
    _errors.clear();
    notifyListeners();
  }

  Future<void> _refresh(String practiceId) async {
    _tasks[practiceId] = await _repository.getTasks(practiceId);
    _status[practiceId] = LoadStatus.loaded;
    _errors.remove(practiceId);
    notifyListeners();
    onChanged?.call(practiceId);
  }
}
