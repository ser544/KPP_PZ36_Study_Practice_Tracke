import 'package:flutter/foundation.dart';

import '../../../core/state/load_status.dart';
import '../data/models/diary_entry.dart';
import '../data/practice_repository.dart';
import 'failure_message.dart';
import 'saving_state.dart';

/// App state for diary entries, kept per practice (newest entry first).
///
/// Operations that change data throw the repository error (`DataFailure`,
/// for example "more than 24 hours per day") so that the form can show it.
class DiaryProvider extends ChangeNotifier with SavingState {
  DiaryProvider(this._repository, {this.onChanged});

  final PracticeRepository _repository;

  /// Called after entries of a practice were changed (total hours refresh).
  final void Function(String practiceId)? onChanged;

  final Map<String, List<DiaryEntry>> _entries = {};
  final Map<String, LoadStatus> _status = {};
  final Map<String, String> _errors = {};

  LoadStatus statusOf(String practiceId) =>
      _status[practiceId] ?? LoadStatus.loading;

  String? errorOf(String practiceId) => _errors[practiceId];

  List<DiaryEntry> entriesOf(String practiceId) =>
      _entries[practiceId] ?? const [];

  DiaryEntry? byId(String practiceId, String entryId) {
    for (final entry in entriesOf(practiceId)) {
      if (entry.id == entryId) return entry;
    }
    return null;
  }

  /// Sum of hours of all entries of the practice.
  double totalHours(String practiceId) {
    final sum = entriesOf(practiceId).fold<double>(0, (s, e) => s + e.hours);
    return (sum * 100).round() / 100;
  }

  /// Loads the entries. The loading state is shown only the first time.
  Future<void> load(String practiceId) async {
    if (!_entries.containsKey(practiceId)) {
      _status[practiceId] = LoadStatus.loading;
      _errors.remove(practiceId);
      notifyListeners();
    }

    try {
      _entries[practiceId] = await _repository.getDiaryEntries(practiceId);
      _status[practiceId] = LoadStatus.loaded;
      _errors.remove(practiceId);
    } catch (error) {
      _status[practiceId] = LoadStatus.error;
      _errors[practiceId] = failureMessage(
        error,
        fallback: 'Не вдалося завантажити щоденник. Спробуйте ще раз.',
      );
    }
    notifyListeners();
  }

  Future<DiaryEntry> add({
    required String practiceId,
    required DateTime date,
    required double hours,
    required String text,
  }) async {
    final entry = await _repository.addDiaryEntry(
      practiceId: practiceId,
      date: date,
      hours: hours,
      text: text,
    );
    await _refresh(practiceId);
    return entry;
  }

  Future<DiaryEntry> update(DiaryEntry entry) async {
    final saved = await _repository.updateDiaryEntry(entry);
    await _refresh(entry.practiceId);
    return saved;
  }

  Future<void> delete(DiaryEntry entry) async {
    await _repository.deleteDiaryEntry(entry.id);
    await _refresh(entry.practiceId);
  }

  /// Creates an entry, or updates [existing]. Returns the saved entry, or
  /// `null` when saving failed (see [saveError]), for example when the day
  /// would get more than 24 hours.
  Future<DiaryEntry?> save({
    DiaryEntry? existing,
    required String practiceId,
    required DateTime date,
    required double hours,
    required String text,
  }) {
    return runSave(
      () => existing == null
          ? add(practiceId: practiceId, date: date, hours: hours, text: text)
          : update(
              existing.copyWith(date: date, hours: hours, text: text.trim()),
            ),
      fallback: 'Не вдалося зберегти запис. Спробуйте ще раз.',
    );
  }

  /// Forgets everything (after sign-out).
  void clear() {
    _entries.clear();
    _status.clear();
    _errors.clear();
    notifyListeners();
  }

  Future<void> _refresh(String practiceId) async {
    _entries[practiceId] = await _repository.getDiaryEntries(practiceId);
    _status[practiceId] = LoadStatus.loaded;
    _errors.remove(practiceId);
    notifyListeners();
    onChanged?.call(practiceId);
  }
}
