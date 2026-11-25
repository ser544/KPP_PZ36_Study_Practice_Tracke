/// A skill the user gained.
///
/// [practiceId] is `null` when the skill was added on the "My skills" screen
/// and is not linked to a particular practice.
class Skill {
  const Skill({
    required this.id,
    required this.title,
    required this.description,
    this.practiceId,
  });

  final String id;
  final String title;
  final String description;
  final String? practiceId;

  Skill copyWith({String? title, String? description}) {
    return Skill(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      practiceId: practiceId,
    );
  }
}
