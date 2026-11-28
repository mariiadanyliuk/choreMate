import 'package:material_ui/material_ui.dart';

import 'app_button.dart';
import 'segmented_control.dart';
import 'task_card.dart';

/// Filter + view switcher + «Додати завдання» action, matching the Figma
/// dashboard toolbar. Reused on the categories and history screens.
class TaskToolbar extends StatelessWidget {
  const TaskToolbar({
    super.key,
    required this.filter,
    required this.onFilterChanged,
    required this.viewMode,
    required this.onViewModeChanged,
    required this.onAddTask,
  });

  final TaskFilter filter;
  final ValueChanged<TaskFilter> onFilterChanged;
  final TaskViewMode viewMode;
  final ValueChanged<TaskViewMode> onViewModeChanged;
  final VoidCallback onAddTask;

  @override
  Widget build(BuildContext context) {
    final Widget filterControl = SegmentedControl(
      value: filter,
      onChanged: onFilterChanged,
      options: const [
        SegmentedOption(TaskFilter.all, 'Усі'),
        SegmentedOption(TaskFilter.todo, 'Нові'),
        SegmentedOption(TaskFilter.inProgress, 'У процесі'),
        SegmentedOption(TaskFilter.done, 'Виконані'),
      ],
    );

    final Widget actions = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SegmentedControl(
          variant: SegmentedControlVariant.view,
          value: viewMode,
          onChanged: onViewModeChanged,
          options: const [
            SegmentedOption(TaskViewMode.list, '☰ Список'),
            SegmentedOption(TaskViewMode.kanban, '⊞ Канбан'),
          ],
        ),
        const SizedBox(width: 8),
        AppButton(label: '+ Додати завдання', onPressed: onAddTask),
      ],
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 760) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: filterControl,
              ),
              const SizedBox(height: 12),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: actions,
              ),
            ],
          );
        }

        return Row(children: [filterControl, const Spacer(), actions]);
      },
    );
  }
}
