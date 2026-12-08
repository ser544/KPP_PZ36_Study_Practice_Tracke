import 'package:flutter/foundation.dart';

import '../../../core/state/load_status.dart';
import '../data/models/practice.dart';
import '../data/practice_repository.dart';
import '../data/practice_stats.dart';
import 'failure_message.dart';
import 'saving_state.dart';

/// App state for practices: the list, its loading status, overview stats
/// and create / edit / delete operations.
///
/// Screens read it with `context.watch` or `Consumer` and call its methods
/// with `context.read`. The methods that change data throw the repository
/// error (`DataFailure`) so that a form can show its message.
class PracticesProvider extends ChangeNotifier with SavingState {
  PracticesProvider(this._repository);

  final PracticeRepository _repository;

  LoadStatus _status = LoadStatus.loading;
  String? _error;
  List<Practice> _practices = const [];
  final Map<String, PracticeStats> _stats = {};

  LoadStatus get status => _status;
  String? get error => _error;

  /// Practices sorted by start date, newest first.
  List<Practice> get practices => _practices;

  /// The "current" date of the app (fixed for the demo data).
  DateTime get today => _repository.today;

  Practice? byId(String id) {
    for (final practice in _practices) {
      if (practice.id == id) return practice;
    }
    return null;
  }

  /// Overview numbers of a practice, or `null` until [loadStats] finishes.
  PracticeStats? statsOf(String practiceId) => _stats[practiceId];

  /// Loads the list. Shows the loading state first, then the data or error.
  Future<void> load() async {
    _status = LoadStatus.loading;
    _error = null;
    notifyListeners();

    try {
      _practices = await _repository.getPractices();
      _status = LoadStatus.loaded;
    } catch (error) {
      _status = LoadStatus.error;
      _error = failureMessage(
        error,
        fallback: 'Не вдалося завантажити практики. Спробуйте ще раз.',
      );
    }
    notifyListeners();
  }

  Future<void> loadStats(String practiceId) async {
    try {
      _stats[practiceId] = await _repository.getStats(practiceId);
    } catch (_) {
      _stats.remove(practiceId);
    }
    notifyListeners();
  }

  Future<Practice> add({
    required String title,
    required String organization,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    final practice = await _repository.addPractice(
      title: title,
      organization: organization,
      startDate: startDate,
      endDate: endDate,
    );
    await _refreshList();
    return practice;
  }

  Future<Practice> update(Practice practice) async {
    final saved = await _repository.updatePractice(practice);
    await _refreshList();
    await loadStats(saved.id);
    return saved;
  }

  /// Deletes the practice together with its tasks, diary and skills.
  Future<void> delete(String id) async {
    await _repository.deletePractice(id);
    _stats.remove(id);
    await _refreshList();
  }

  /// Forgets the overview numbers and reloads the list (after sign-out).
  Future<void> reset() async {
    _stats.clear();
    await load();
  }

  /// Creates a practice, or updates [existing]. Returns the saved practice,
  /// or `null` when saving failed (see [saveError]).
  Future<Practice?> save({
    Practice? existing,
    required String title,
    required String organization,
    required DateTime startDate,
    required DateTime endDate,
  }) {
    return runSave(
      () => existing == null
          ? add(
              title: title,
              organization: organization,
              startDate: startDate,
              endDate: endDate,
            )
          : update(
              existing.copyWith(
                title: title.trim(),
                organization: organization.trim(),
                startDate: startDate,
                endDate: endDate,
              ),
            ),
      fallback: 'Не вдалося зберегти практику. Спробуйте ще раз.',
    );
  }

  /// Forgets everything and goes back to "loading" (after sign-out).
  void clear() {
    _stats.clear();
    _practices = const [];
    _error = null;
    _status = LoadStatus.loading;
    notifyListeners();
  }

  Future<void> _refreshList() async {
    _practices = await _repository.getPractices();
    notifyListeners();
  }
}
