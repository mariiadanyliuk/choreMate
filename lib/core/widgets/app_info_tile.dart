import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../constants/app_colors.dart';

/// A single grey info tile used in the task details grid (Категорія,
/// Виконавець, Дедлайн, …). Reusable on profile and household screens.
class AppInfoTile extends StatelessWidget {
  const AppInfoTile({
    super.key,
    required this.label,
    required this.value,
    this.background = const Color(0xFFF7F7F8),
    this.padding = const EdgeInsets.all(12),
    this.borderRadius = 8,
  });

  final String label;
  final String value;
  final Color background;
  final EdgeInsetsGeometry padding;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: AppColors.faint,
              height: 16.5 / 11,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.heading,
              height: 20 / 14,
            ),
          ),
        ],
      ),
    );
  }
}

/// Two-column (by default) grid of [AppInfoTile]s with a 12px gap, matching
/// the Figma details modal. Collapses to one column on narrow widths.
class AppInfoGrid extends StatelessWidget {
  const AppInfoGrid({
    super.key,
    required this.children,
    this.columns = 2,
    this.gap = 12,
    this.fullWidthLast = false,
  });

  final List<Widget> children;
  final int columns;
  final double gap;

  /// Stretch the final tile across the full width when the row is incomplete.
  /// Keeps the details grid visually closed when an odd number of tiles remains
  /// (e.g. the task details after dropping the reminder tile).
  final bool fullWidthLast;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final int resolvedColumns =
            constraints.maxWidth < 360 ? 1 : columns;
        final double itemWidth =
            (constraints.maxWidth - gap * (resolvedColumns - 1)) /
                resolvedColumns;
        final bool stretchLast =
            fullWidthLast &&
            resolvedColumns > 1 &&
            children.isNotEmpty &&
            children.length % resolvedColumns != 0;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (int i = 0; i < children.length; i++)
              SizedBox(
                width: stretchLast && i == children.length - 1
                    ? constraints.maxWidth
                    : itemWidth,
                child: children[i],
              ),
          ],
        );
      },
    );
  }
}