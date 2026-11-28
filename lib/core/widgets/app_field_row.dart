import 'package:material_ui/material_ui.dart';

/// Places two fields side by side on wide screens and stacks them on narrow
/// ones, matching the two-up rows in the task form (category/assignee,
/// deadline/status).
class AppFieldRow extends StatelessWidget {
  const AppFieldRow({
    super.key,
    required this.children,
    this.gap = 16,
    this.breakpoint = 520,
  });

  final List<Widget> children;
  final double gap;
  final double breakpoint;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final bool stack = constraints.maxWidth < breakpoint;
        if (stack) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (int i = 0; i < children.length; i++) ...[
                if (i > 0) SizedBox(height: gap),
                children[i],
              ],
            ],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (int i = 0; i < children.length; i++) ...[
              if (i > 0) SizedBox(width: gap),
              Expanded(child: children[i]),
            ],
          ],
        );
      },
    );
  }
}
