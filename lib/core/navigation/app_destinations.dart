import '../widgets/app_sidebar.dart';

/// Canonical sidebar navigation used by every signed-in screen, so the rail
/// stays identical while moving between dashboard, household and profile.
List<SidebarDestination> appSidebarDestinations({int overdueCount = 0}) {
  return [
    SidebarDestination(
      label: 'Дашборд',
      glyph: '⊞',
      // No «0» badge when nothing is overdue.
      badgeCount: overdueCount > 0 ? overdueCount : null,
    ),
    const SidebarDestination(label: 'Категорії', glyph: '⊟'),
    const SidebarDestination(label: 'Історія', glyph: '◷'),
    const SidebarDestination(label: 'Домогосподарство', glyph: '♡'),
    const SidebarDestination(label: 'Профіль', glyph: '◯'),
  ];
}

/// Index of each destination in [appSidebarDestinations].
class AppDestination {
  static const int dashboard = 0;
  static const int categories = 1;
  static const int history = 2;
  static const int household = 3;
  static const int profile = 4;
}
