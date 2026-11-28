import 'package:material_ui/material_ui.dart';

class AppColors {
  static const Color primary = Color(0xFFB33F5B);
  static const Color primaryLight = Color(0xFFFDF2F4);
  static const Color background = Color(0xFFF7F7F8);
  static const Color surface = Colors.white;
  static const Color textPrimary = Color(0xFF1E1E1E);
  static const Color textSecondary = Color(0xFF757575);
  static const Color border = Color(0xFFE5E5E5);

  static const Color priorityHigh = Color(0xFFFFF1F0);
  static const Color priorityHighText = Color(0xFFE54D42);
  static const Color priorityMedium = Color(0xFFFFFBE6);
  static const Color priorityMediumText = Color(0xFFD48806);
  static const Color priorityLow = Color(0xFFF5F5F5);
  static const Color priorityLowText = Color(0xFF595959);

  // Refined design-system tokens (ChoreMate Figma, refined screen set).
  static const Color heading = Color(0xFF111114);
  static const Color label = Color(0xFF3D3D46);
  static const Color subtle = Color(0xFF6E6E7E);
  static const Color faint = Color(0xFF9898A8);
  static const Color borderSoft = Color(0xFFE2E2E6);

  /// Soft rose — avatars, selected navigation, «Нове» status.
  static const Color primarySoft = Color(0xFFF8E9ED);

  /// Softer brand rose (kanban header accents).
  static const Color primarySoftened = Color(0xFFB85F5F);

  /// Warm coral — «Високий» priority, «У процесі» accents.
  static const Color coral = Color(0xFFDC7448);

  /// Cream — «На сьогодні» banner, «Середній» priority.
  static const Color cream = Color(0xFFFBF3D9);

  /// Pale peach — «Виконано» status.
  static const Color doneTint = Color(0xFFFBECE5);

  /// Olive gold — cream foreground («Середній», «Двір», «Виконано»).
  static const Color olive = Color(0xFF765B14);

  /// Category accent colors (chips use [Color.withValues](alpha 0.09) bg).
  static const Color categoryGold = Color(0xFFE8B84A);
  static const Color categoryMauve = Color(0xFF8F5265);
  static const Color categoryRust = Color(0xFFA94827);

  /// Overdue accent — card border for overdue tasks.
  static const Color danger = Color(0xFFE57373);

  /// Overdue card background.
  static const Color dangerTint = Color(0xFFFFF0F0);

  /// Gray chip background («Низький»).
  static const Color grayTint = Color(0xFFEDEDEF);

  /// Destructive actions (delete buttons).
  static const Color dangerStrong = Color(0xFFC92A2A);

  /// «Небезпечна зона» heading in the current settings design.
  static const Color dangerHeading = Color(0xFFB85F5F);

  /// Soft red border of the danger-zone card.
  static const Color dangerBorder = Color(0xFFFFF0F0);
}
