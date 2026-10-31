/// A household member selectable as a task assignee.
class TaskAssignee {
  const TaskAssignee({required this.name, required this.initials});

  final String name;
  final String initials;
}

/// Household members from the Figma dataset. Reused by the create/edit task
/// form, task details and, later, the household members screen.
const List<TaskAssignee> taskAssignees = [
  TaskAssignee(name: 'Марія Данилюк', initials: 'МД'),
  TaskAssignee(name: 'Петро Данилюк', initials: 'ПД'),
  TaskAssignee(name: 'Олена Данилюк', initials: 'ОД'),
];

TaskAssignee assigneeByName(String name) => taskAssignees.firstWhere(
  (assignee) => assignee.name == name,
  orElse: () => taskAssignees.first,
);

TaskAssignee assigneeByInitials(String initials) => taskAssignees.firstWhere(
  (assignee) => assignee.initials == initials,
  orElse: () => taskAssignees.first,
);
