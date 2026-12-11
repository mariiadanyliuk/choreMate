import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';

import '../core/constants/app_colors.dart';
import '../core/widgets/task_card.dart';

/// Firestore mapping for the chore model [TaskData]
/// (`households/{householdId}/tasks/{taskId}`).
///
/// The UI keeps working with the existing immutable [TaskData]; this file is
/// the single place that knows how a chore looks inside Cloud Firestore.
extension TaskDataFirestore on TaskData {
  Map<String, dynamic> toFirestore({String? authorUid}) {
    final DateTime? due = DateTime.tryParse(dueDateText.replaceFirst(' ', 'T'));
    return <String, dynamic>{
      'title': title,
      'description': description,
      'categoryName': category.name,
      'categoryEmoji': category.emoji,
      'categoryColor': category.color.toARGB32(),
      'dueDateText': dueDateText,
      'dueDate': due == null ? null : Timestamp.fromDate(due),
      'priority': priority.name,
      'status': status.name,
      'assigneeInitials': assigneeInitials,
      'author': author,
      'authorUid': ?authorUid,
      'createdAt': createdAt,
      'reminder': reminder,
      'dueToday': dueToday,
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }
}

/// Builds a [TaskData] from a Firestore document (or the local JSON cache,
/// which uses the same keys).
TaskData taskFromMap(String id, Map<String, dynamic> map) {
  const TaskCategory fallback = TaskCategory(
    emoji: '🍳',
    name: 'Кухня',
    color: AppColors.coral,
  );
  final int colorValue =
      (map['categoryColor'] as num?)?.toInt() ?? fallback.color.toARGB32();

  return TaskData(
    id: (map['id'] as String?)?.isNotEmpty == true ? map['id'] as String : id,
    title: (map['title'] as String?) ?? '',
    category: TaskCategory(
      emoji: (map['categoryEmoji'] as String?) ?? fallback.emoji,
      name: (map['categoryName'] as String?) ?? fallback.name,
      color: Color(colorValue),
    ),
    dueDateText: (map['dueDateText'] as String?) ?? '',
    priority: TaskPriority.values.firstWhere(
      (TaskPriority value) => value.name == map['priority'],
      orElse: () => TaskPriority.medium,
    ),
    status: TaskStatus.values.firstWhere(
      (TaskStatus value) => value.name == map['status'],
      orElse: () => TaskStatus.todo,
    ),
    assigneeInitials: (map['assigneeInitials'] as String?) ?? 'МД',
    description: (map['description'] as String?) ?? '',
    author: (map['author'] as String?) ?? 'Марія Данилюк',
    createdAt: (map['createdAt'] as String?) ?? '2026-09-20',
    reminder: (map['reminder'] as String?) ?? '✓ 09:00',
    dueToday: (map['dueToday'] as bool?) ?? false,
  );
}

/// Firestore mapping for a category (`households/{householdId}/categories`).
extension TaskCategoryFirestore on TaskCategory {
  Map<String, dynamic> toFirestore(int order) => <String, dynamic>{
    'name': name,
    'emoji': emoji,
    'color': color.toARGB32(),
    'description': description,
    'order': order,
  };
}

TaskCategory? categoryFromMap(Map<String, dynamic> map) {
  final Object? name = map['name'];
  if (name is! String || name.trim().isEmpty) return null;
  final Object? emoji = map['emoji'];
  final Object? color = map['color'];
  final Object? description = map['description'];
  return TaskCategory(
    emoji: emoji is String && emoji.trim().isNotEmpty ? emoji : '🏷️',
    name: name.trim(),
    description: description is String ? description.trim() : '',
    color: color is num ? Color(color.toInt()) : AppColors.coral,
  );
}
