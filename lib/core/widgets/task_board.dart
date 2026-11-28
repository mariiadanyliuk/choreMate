import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

import '../constants/app_colors.dart';
import 'task_card.dart';

/// One status column in a [TaskBoard].
class TaskBoardColumn {
  const TaskBoardColumn({
    required this.title,
    required this.accent,
    required this.tasks,
  });

  final String title;
  final Color accent;
  final List<TaskData> tasks;
}

/// Kanban board with underlined column headers, matching the Figma
/// «Канбан» dashboard view. Reused wherever tasks are grouped by status.
class TaskBoard extends StatelessWidget {
  const TaskBoard({
    super.key,
    required this.columns,
    this.minColumnWidth = 280,
    this.onTaskTap,
  });

  final List<TaskBoardColumn> columns;
  final double minColumnWidth;
  final void Function(TaskData task)? onTaskTap;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double gap = 16;
        final double requiredWidth =
            columns.length * minColumnWidth + (columns.length - 1) * gap;

        if (constraints.maxWidth >= requiredWidth) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (int i = 0; i < columns.length; i++) ...[
                if (i > 0) SizedBox(width: gap),
                Expanded(
                  child: _BoardColumn(column: columns[i], onTaskTap: onTaskTap),
                ),
              ],
            ],
          );
        }

        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (int i = 0; i < columns.length; i++) ...[
                if (i > 0) SizedBox(width: gap),
                SizedBox(
                  width: minColumnWidth,
                  child: _BoardColumn(column: columns[i], onTaskTap: onTaskTap),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _BoardColumn extends StatelessWidget {
  const _BoardColumn({required this.column, this.onTaskTap});

  final TaskBoardColumn column;
  final void Function(TaskData task)? onTaskTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.only(bottom: 8),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(color: column.accent, width: 1.6),
            ),
          ),
          child: Row(
            children: [
              Text(
                column.title,
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.heading,
                  height: 20 / 14,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(9999),
                ),
                child: Text(
                  '${column.tasks.length}',
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: column.accent,
                    height: 16.5 / 11,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: column.tasks.length,
          itemBuilder: (BuildContext context, int i) {
            return Padding(
              padding: EdgeInsets.only(top: i == 0 ? 0 : 8),
              child: TaskCard(
                task: column.tasks[i],
                compact: true,
                onTap: onTaskTap == null
                    ? null
                    : () => onTaskTap!(column.tasks[i]),
              ),
            );
          },
        ),
      ],
    );
  }
}
