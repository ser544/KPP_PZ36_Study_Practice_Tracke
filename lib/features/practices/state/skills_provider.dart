import 'package:flutter/foundation.dart';

import '../../../core/state/load_status.dart';
import '../data/models/skill.dart';
import '../data/practice_repository.dart';
import 'failure_message.dart';
import 'saving_state.dart';

/// App state for skills: all skills of the user with create / edit / delete.
class SkillsProvider extends ChangeNotifier with SavingState {
  SkillsProvider(this._repository);

  final PracticeRepository _repository;

  LoadStatus _status = LoadStatus.loading;
  String? _error;
  List<Skill> _skills = const [];

  LoadStatus get status => _status;
  String? get error => _error;
  List<Skill> get skills => _skills;

  Skill? byId(String id) {
    for (final skill in _skills) {
      if (skill.id == id) return skill;
    }
    return null;
  }

  /// Skills gained during one practice.
  List<Skill> forPractice(String practiceId) {
    return _skills.where((s) => s.practiceId == practiceId).toList();
  }

  Future<void> load() async {
    _status = LoadStatus.loading;
    _error = null;
    notifyListeners();

    try {
      _skills = await _repository.getSkills();
      _status = LoadStatus.loaded;
    } catch (error) {
      _status = LoadStatus.error;
      _error = failureMessage(
        error,
        fallback: 'Не вдалося завантажити навички. Спробуйте ще раз.',
      );
    }
    notifyListeners();
  }

  Future<Skill> add({
    String? practiceId,
    required String title,
    required String description,
  }) async {
    final skill = await _repository.addSkill(
      practiceId: practiceId,
      title: title,
      description: description,
    );
    await _refresh();
    return skill;
  }

  Future<Skill> update(Skill skill) async {
    final saved = await _repository.updateSkill(skill);
    await _refresh();
    return saved;
  }

  Future<void> delete(String id) async {
    await _repository.deleteSkill(id);
    await _refresh();
  }

  /// Creates a skill, or updates [existing]. Returns the saved skill, or
  /// `null` when saving failed (see [saveError]).
  Future<Skill?> save({
    Skill? existing,
    String? practiceId,
    required String title,
    required String description,
  }) {
    return runSave(
      () => existing == null
          ? add(practiceId: practiceId, title: title, description: description)
          : update(
              existing.copyWith(
                title: title.trim(),
                description: description.trim(),
              ),
            ),
      fallback: 'Не вдалося зберегти навичку. Спробуйте ще раз.',
    );
  }

  /// Forgets everything and goes back to "loading" (after sign-out).
  void clear() {
    _skills = const [];
    _error = null;
    _status = LoadStatus.loading;
    notifyListeners();
  }

  Future<void> _refresh() async {
    _skills = await _repository.getSkills();
    notifyListeners();
  }
}
