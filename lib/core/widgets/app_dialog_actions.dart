import 'package:material_ui/material_ui.dart';

import 'app_button.dart';

/// Responsive modal footer (cancel + confirm) with a 12px gap. Stacks the
/// buttons on narrow screens. Reusable across task dialogs and confirmations.
class AppDialogActions extends StatelessWidget {
  const AppDialogActions({
    super.key,
    required this.cancelLabel,
    required this.confirmLabel,
    required this.onCancel,
    required this.onConfirm,
    this.confirmBackground = const Color(0xFFB33F5B),
    this.confirmForeground = Colors.white,
    this.cancelBackground = const Color(0xFFF7F7F8),
    this.cancelForeground = const Color(0xFF111114),
    this.gap = 12,
    this.height = 40,
    this.breakpoint = 360,
  });

  final String cancelLabel;
  final String confirmLabel;
  final VoidCallback onCancel;
  final VoidCallback onConfirm;
  final Color confirmBackground;
  final Color confirmForeground;
  final Color cancelBackground;
  final Color cancelForeground;
  final double gap;
  final double height;
  final double breakpoint;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final bool stack = constraints.maxWidth < breakpoint;
        final Widget cancel = AppButton(
          label: cancelLabel,
          onPressed: onCancel,
          height: height,
          expand: true,
          background: cancelBackground,
          foreground: cancelForeground,
          borderColor: const Color(0xFFE2E2E6),
        );
        final Widget confirm = AppButton(
          label: confirmLabel,
          onPressed: onConfirm,
          height: height,
          expand: true,
          background: confirmBackground,
          foreground: confirmForeground,
        );

        if (stack) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              cancel,
              SizedBox(height: gap),
              confirm,
            ],
          );
        }
        return Row(
          children: [
            Expanded(child: cancel),
            SizedBox(width: gap),
            Expanded(child: confirm),
          ],
        );
      },
    );
  }
}
