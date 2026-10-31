import 'package:flutter/material.dart';

import '../constants/app_colors.dart';

/// Circular initials avatar (МД, ПД, ОД…) used in the nav user card, the
/// top bar and on task cards.
class UserAvatar extends StatelessWidget {
  const UserAvatar({
    super.key,
    required this.initials,
    this.size = 36,
    this.background = AppColors.primarySoft,
    this.foreground = AppColors.primary,
    this.fontSize,
  });

  final String initials;
  final double size;
  final Color background;
  final Color foreground;

  /// Optional explicit type size (profile uses 16 inside the 48px avatar).
  final double? fontSize;

  @override
  Widget build(BuildContext context) {
    final double resolvedFontSize = fontSize ?? (size < 26 ? 10 : 13);
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: background, shape: BoxShape.circle),
      child: Text(
        initials,
        style: TextStyle(
          fontSize: resolvedFontSize,
          fontWeight: FontWeight.w600,
          color: foreground,
        ),
      ),
    );
  }
}
