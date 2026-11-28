import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

import '../constants/app_colors.dart';
import '../session/current_user.dart';
import 'app_badge.dart';
import 'app_card.dart';
import 'user_avatar.dart';

/// Task state as shown on the dashboard (Figma statuses: Нове, У процесі,
/// Виконано, Прострочено).
enum TaskStatus {
  todo('Нове'),
  inProgress('У процесі'),
  done('Виконано'),
  overdue('Прострочено');

  const TaskStatus(this.label);

  final String label;
}

/// Task priority (Високий / Середній / Низький).
enum TaskPriority {
  high('↑ Високий'),
  medium('→ Середній'),
  low('↓ Низький');

  const TaskPriority(this.label);

  final String label;
}

/// Status tint pair used by badges, quick-select buttons and kanban accents.
extension TaskStatusPalette on TaskStatus {
  Color get accent {
    switch (this) {
      case TaskStatus.todo:
        return AppColors.primary;
      case TaskStatus.inProgress:
        return AppColors.categoryRust;
      case TaskStatus.done:
        return AppColors.olive;
      case TaskStatus.overdue:
        return AppColors.primarySoftened;
    }
  }

  Color get tint {
    switch (this) {
      case TaskStatus.todo:
        return AppColors.primarySoft;
      case TaskStatus.inProgress:
        return AppColors.doneTint;
      case TaskStatus.done:
        return AppColors.cream;
      case TaskStatus.overdue:
        return AppColors.dangerTint;
    }
  }
}

/// Priority tint pair used by badges and the form priority selector.
extension TaskPriorityPalette on TaskPriority {
  Color get foreground {
    switch (this) {
      case TaskPriority.high:
        return AppColors.coral;
      case TaskPriority.medium:
        return AppColors.olive;
      case TaskPriority.low:
        return AppColors.priorityLowText;
    }
  }

  Color get background {
    switch (this) {
      case TaskPriority.high:
        return AppColors.doneTint;
      case TaskPriority.medium:
        return AppColors.cream;
      case TaskPriority.low:
        return AppColors.grayTint;
    }
  }
}

/// List vs. kanban presentation.
enum TaskViewMode { list, kanban }

/// Toolbar status filter (Усі / Нові / У процесі / Виконані).
enum TaskFilter { all, todo, inProgress, done }

/// Task sorting available from the dashboard toolbar.
enum TaskSort {
  defaultOrder('За замовчуванням'),
  dueDate('За терміном'),
  priority('За пріоритетом'),
  title('За назвою');

  const TaskSort(this.label);

  final String label;
}

class TaskCategory {
  const TaskCategory({
    required this.emoji,
    required this.name,
    required this.color,
    this.description = '',
  });

  final String emoji;
  final String name;
  final Color color;

  /// Optional note shown in the category dialog (Figma 140:2777).
  final String description;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TaskCategory &&
          other.emoji == emoji &&
          other.name == name &&
          other.color == color &&
          other.description == description;

  @override
  int get hashCode => Object.hash(emoji, name, color, description);
}

/// Colored category chip — emoji + name on a 9% tint of the category color.
/// Reusable on task cards, the categories screen and filters.
class CategoryChip extends StatelessWidget {
  const CategoryChip({super.key, required this.category, this.fontSize = 11});

  final TaskCategory category;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: category.color.withValues(alpha: 0.09),
        borderRadius: BorderRadius.circular(9999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(category.emoji, style: TextStyle(fontSize: fontSize)),
          const SizedBox(width: 4),
          Text(
            category.name,
            style: GoogleFonts.inter(
              fontSize: fontSize,
              fontWeight: FontWeight.w500,
              color: category.color,
              height: 16.5 / fontSize,
            ),
          ),
        ],
      ),
    );
  }
}

/// Immutable demo task record rendered by [TaskCard].
class TaskData {
  const TaskData({
    this.id = '',
    required this.title,
    required this.category,
    required this.dueDateText,
    required this.priority,
    required this.status,
    required this.assigneeInitials,
    this.description = '',
    this.author = 'Марія Данилюк',
    this.createdAt = '2026-09-20',
    this.reminder = '✓ 09:00',
    this.dueToday = false,
  });

  /// Stable identifier used by the repository/BLoC CRUD operations.
  final String id;
  final String title;
  final TaskCategory category;
  final String dueDateText;
  final TaskPriority priority;
  final TaskStatus status;
  final String assigneeInitials;
  final String description;
  final String author;
  final String createdAt;
  final String reminder;

  /// Shown as a chip in the «На сьогодні» banner.
  final bool dueToday;

  TaskData copyWith({
    String? id,
    String? title,
    TaskCategory? category,
    String? dueDateText,
    TaskPriority? priority,
    TaskStatus? status,
    String? assigneeInitials,
    String? description,
    String? author,
    String? createdAt,
    String? reminder,
    bool? dueToday,
  }) {
    return TaskData(
      id: id ?? this.id,
      title: title ?? this.title,
      category: category ?? this.category,
      dueDateText: dueDateText ?? this.dueDateText,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      assigneeInitials: assigneeInitials ?? this.assigneeInitials,
      description: description ?? this.description,
      author: author ?? this.author,
      createdAt: createdAt ?? this.createdAt,
      reminder: reminder ?? this.reminder,
      dueToday: dueToday ?? this.dueToday,
    );
  }
}

/// Soft priority badge per the design (Високий — coral, Середній — cream,
/// Низький — gray).
class PriorityBadge extends StatelessWidget {
  const PriorityBadge({super.key, required this.priority, this.fontSize = 11});

  final TaskPriority priority;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    switch (priority) {
      case TaskPriority.high:
        return AppBadge(
          text: '↑ Високий',
          foreground: AppColors.coral,
          background: AppColors.doneTint,
          fontSize: fontSize,
        );
      case TaskPriority.medium:
        return AppBadge(
          text: '→ Середній',
          foreground: AppColors.olive,
          background: AppColors.cream,
          fontSize: fontSize,
        );
      case TaskPriority.low:
        return AppBadge(
          text: '↓ Низький',
          foreground: AppColors.subtle,
          background: AppColors.grayTint,
          fontSize: fontSize,
        );
    }
  }
}

/// Status pill shown on cards: a 6px dot + label. Each state uses its Figma
/// tint (rose for Нове, peach for У процесі, cream for Виконано, red for
/// Прострочено).
class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.status, this.fontSize = 11});

  final TaskStatus status;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    switch (status) {
      case TaskStatus.todo:
        return AppBadge(
          text: 'Нове',
          foreground: AppColors.primary,
          background: AppColors.primarySoft,
          dotColor: AppColors.primary,
          fontSize: fontSize,
        );
      case TaskStatus.inProgress:
        return AppBadge(
          text: 'У процесі',
          foreground: AppColors.categoryRust,
          background: AppColors.doneTint,
          dotColor: AppColors.categoryRust,
          fontSize: fontSize,
        );
      case TaskStatus.done:
        return AppBadge(
          text: 'Виконано',
          foreground: AppColors.olive,
          background: AppColors.cream,
          dotColor: AppColors.olive,
          fontSize: fontSize,
        );
      case TaskStatus.overdue:
        return AppBadge(
          text: 'Прострочено',
          foreground: AppColors.primarySoftened,
          background: AppColors.dangerTint,
          dotColor: AppColors.primarySoftened,
          fontSize: fontSize,
        );
    }
  }
}

/// Task card for the dashboard list (compact = false) and kanban columns
/// (compact = true). Overdue cards get the tinted red background + border.
class TaskCard extends StatelessWidget {
  const TaskCard({
    super.key,
    required this.task,
    this.compact = false,
    this.onTap,
  });

  final TaskData task;
  final bool compact;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    const double metaSize = 11;

    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 130),
      child: AppCard(
        padding: const EdgeInsets.all(16),
        background: _background,
        borderColor: _border,
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    task.title,
                    maxLines: compact ? 2 : 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.heading,
                      height: 19.25 / 14,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                PriorityBadge(priority: task.priority, fontSize: metaSize),
              ],
            ),
            const SizedBox(height: 12),
            CategoryChip(category: task.category, fontSize: metaSize),
            const SizedBox(height: 12),
            Row(
              children: [
                const Text('📅', style: TextStyle(fontSize: metaSize)),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    task.dueDateText,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.inter(
                      fontSize: metaSize,
                      color: AppColors.faint,
                      height: 16.5 / metaSize,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                StatusBadge(status: task.status, fontSize: metaSize),
                const SizedBox(width: 8),
                UserAvatar(
                  initials: task.assigneeInitials,
                  size: 28,
                  imageUrl: currentUserPhotoFor(task.assigneeInitials),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Color? get _background {
    switch (task.status) {
      case TaskStatus.overdue:
        return AppColors.dangerTint;
      default:
        return null;
    }
  }

  Color? get _border {
    switch (task.status) {
      case TaskStatus.overdue:
        return AppColors.danger;
      default:
        return AppColors.borderSoft;
    }
  }
}
