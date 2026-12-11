import 'dart:ui';

import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

import '../constants/app_colors.dart';
import '../constants/app_shadows.dart';

/// White rounded modal panel used across the signed-in screens
/// (household onboarding, «Запросити учасника», confirmation dialogs…).
///
/// The header supports the two variants from the Figma set:
/// - a large 40px brand icon above the title (household onboarding);
/// - a plain title with an optional close button (compact dialogs).
class AppModal extends StatelessWidget {
  const AppModal({
    super.key,
    required this.title,
    required this.child,
    this.icon,
    this.subtitle,
    this.width = 768,
    this.headerPadding = const EdgeInsets.fromLTRB(32, 24, 32, 24),
    this.bodyPadding = const EdgeInsets.all(32),
    this.bodyColor = Colors.white,
    this.onClose,
    this.borderRadius = 16,
    this.titleFontSize = 24,
    this.titleFontWeight = FontWeight.w700,
    this.titleColor = AppColors.heading,
  });

  final String title;
  final Widget child;

  /// Optional glyph shown in a 40px brand square, e.g. `⌂`.
  final String? icon;

  /// Optional line under the title, e.g. the onboarding explanation.
  final String? subtitle;

  /// Preferred width. It is clamped by the available width on small screens.
  final double width;
  final EdgeInsetsGeometry headerPadding;
  final EdgeInsetsGeometry bodyPadding;
  final Color bodyColor;

  /// Shows a 32px ✕ button in the header when provided.
  final VoidCallback? onClose;
  final double borderRadius;
  final double titleFontSize;
  final FontWeight titleFontWeight;
  final Color titleColor;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double resolvedWidth = width > constraints.maxWidth
            ? constraints.maxWidth
            : width;
        return Material(
          type: MaterialType.transparency,
          child: Container(
            width: resolvedWidth,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(borderRadius),
              border: Border.all(color: AppColors.borderSoft, width: 0.8),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.25),
                  offset: const Offset(0, 25),
                  blurRadius: 50,
                  spreadRadius: -12,
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: headerPadding,
                  decoration: const BoxDecoration(
                    border: Border(
                      bottom: BorderSide(
                        color: AppColors.borderSoft,
                        width: 0.8,
                      ),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (icon != null) ...[
                        Container(
                          width: 40,
                          height: 40,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            icon!,
                            style: GoogleFonts.inter(
                              fontSize: 18,
                              color: Colors.white,
                              height: 28 / 18,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              title,
                              style: GoogleFonts.inter(
                                fontSize: titleFontSize,
                                fontWeight: titleFontWeight,
                                color: titleColor,
                                height: (titleFontSize + 8) / titleFontSize,
                              ),
                            ),
                          ),
                          if (onClose != null)
                            Padding(
                              padding: const EdgeInsets.only(left: 12),
                              child: _ModalCloseButton(onTap: onClose!),
                            ),
                        ],
                      ),
                      if (subtitle != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          subtitle!,
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            color: AppColors.subtle,
                            height: 20 / 14,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                Container(
                  decoration: BoxDecoration(
                    color: bodyColor,
                    borderRadius: BorderRadius.vertical(
                      bottom: Radius.circular(borderRadius - 0.8),
                    ),
                  ),
                  padding: bodyPadding,
                  child: child,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Shows [child] (typically an [AppModal]) centered with a blurred scrim
/// (rgba(0,0,0,0.4) + 8px backdrop blur), matching the Figma overlay 127:1574.
Future<T?> showAppModal<T>(
  BuildContext context, {
  required Widget child,
  bool barrierDismissible = true,
}) {
  // A modal opened from inside another app modal (e.g. the date picker over
  // the task form) reuses the scrim that is already on screen: it adds no
  // second dim or blur, and the modal below hides itself while covered. The
  // user sees one modal on one scrim. Dropdown menus are not app modals, so
  // they never hide the form.
  final _AppModalScope? parent = context
      .getInheritedWidgetOfExactType<_AppModalScope>();
  final bool nested = parent != null;
  final ValueNotifier<int> covered = ValueNotifier<int>(0);

  parent?.covered.value++;
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    barrierLabel: 'modal',
    barrierColor: nested
        ? Colors.transparent
        : Colors.black.withValues(alpha: 0.4),
    transitionDuration: Duration.zero,
    pageBuilder: (context, animation, secondaryAnimation) {
      // Offstage keeps the form's state (typed text, selections) intact
      // while a nested modal is open.
      final Widget panel = _AppModalScope(
        covered: covered,
        child: ValueListenableBuilder<int>(
          valueListenable: covered,
          builder: (BuildContext context, int count, Widget? panelChild) =>
              Offstage(offstage: count > 0, child: panelChild),
          child: GestureDetector(onTap: () {}, child: child),
        ),
      );
      final Widget content = Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: SingleChildScrollView(child: panel),
        ),
      );
      return GestureDetector(
        onTap: barrierDismissible ? () => Navigator.of(context).pop() : null,
        behavior: HitTestBehavior.opaque,
        child: Material(
          color: Colors.transparent,
          child: nested
              ? content
              : BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                  child: content,
                ),
        ),
      );
    },
  ).whenComplete(() {
    if (parent != null && parent.covered.value > 0) parent.covered.value--;
  });
}

/// Marks the subtree of an app modal so a modal opened from inside it knows
/// it is nested, and lets it hide the parent panel while covering it.
class _AppModalScope extends InheritedWidget {
  const _AppModalScope({required this.covered, required super.child});

  /// Number of app modals currently open on top of this one.
  final ValueNotifier<int> covered;

  @override
  bool updateShouldNotify(_AppModalScope oldWidget) =>
      covered != oldWidget.covered;
}

/// Compact 32px ✕ / clear button. Idle it is invisible against the modal
/// header; while pressed it becomes a raised white tile with the Figma
/// two-layer shadow, matching the selected filter/pressed option pills.
class _ModalCloseButton extends StatefulWidget {
  const _ModalCloseButton({required this.onTap});

  final VoidCallback onTap;

  @override
  State<_ModalCloseButton> createState() => _ModalCloseButtonState();
}

class _ModalCloseButtonState extends State<_ModalCloseButton> {
  bool _pressed = false;
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) => setState(() => _pressed = false),
        onTapCancel: () => setState(() => _pressed = false),
        onTap: widget.onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 90),
          curve: Curves.easeOut,
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: _pressed
                ? Colors.white
                : (_hovered ? AppColors.background : Colors.transparent),
            borderRadius: BorderRadius.circular(8),
            boxShadow: _pressed ? AppShadows.raised : null,
          ),
          child: Center(
            child: Text(
              '✕',
              style: GoogleFonts.inter(
                fontSize: 14,
                color: AppColors.label,
                height: 24 / 14,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
