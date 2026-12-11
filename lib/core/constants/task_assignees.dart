import 'package:flutter/foundation.dart';

/// A household member selectable as a task assignee.
class TaskAssignee {
  const TaskAssignee({
    required this.name,
    required this.initials,
    this.photoUrl,
  });

  final String name;
  final String initials;

  /// Profile photo from Cloud Storage, when the member uploaded one.
  final String? photoUrl;

  @override
  bool operator ==(Object other) =>
      other is TaskAssignee &&
      other.name == name &&
      other.initials == initials &&
      other.photoUrl == photoUrl;

  @override
  int get hashCode => Object.hash(name, initials, photoUrl);
}

/// The family from the Figma dataset. Used until the household members
/// arrive from Firestore, and offline / in widget tests.
const List<TaskAssignee> sampleAssignees = [
  TaskAssignee(name: 'Марія Данилюк', initials: 'МД'),
  TaskAssignee(name: 'Петро Данилюк', initials: 'ПД'),
  TaskAssignee(name: 'Олена Данилюк', initials: 'ОД'),
];

/// Current household members (admin first), kept in sync with
/// `households/{id}/members` by `syncHouseholdAssignees`.
final ValueNotifier<List<TaskAssignee>> householdAssignees =
    ValueNotifier<List<TaskAssignee>>(sampleAssignees);

/// Members selectable in the task form and the history filter.
List<TaskAssignee> get taskAssignees => householdAssignees.value;

TaskAssignee assigneeByName(String name) => taskAssignees.firstWhere(
  (assignee) => assignee.name == name,
  orElse: () => taskAssignees.first,
);

/// Unknown initials (e.g. a removed member or the sample «МД» of the demo
/// chores) resolve to the first entry — the household admin.
TaskAssignee assigneeByInitials(String initials) => taskAssignees.firstWhere(
  (assignee) => assignee.initials == initials,
  orElse: () => taskAssignees.first,
);
