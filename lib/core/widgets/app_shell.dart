import 'package:material_ui/material_ui.dart';

import '../constants/app_colors.dart';
import 'app_page_header.dart';
import 'app_sidebar.dart';

/// Shared signed-in scaffold: the 260px [AppSidebar] on wide screens, a
/// drawer below 1000px, and a header + content column. Screens pass their own
/// content and sidebar selection; the header defaults to [AppPageHeader] and
/// can be replaced with a custom top bar.
class AppShell extends StatefulWidget {
  const AppShell({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.householdName,
    required this.child,
    this.onDestinationSelected,
    this.onUserTap,
    this.title,
    this.subtitle,
    this.header,
    this.headerTrailing,
    this.userName = 'Марія Данилюк',
    this.userRole = 'Адміністратор',
    this.userInitials = 'МД',
    this.userPhotoUrl,
    this.backgroundColor = AppColors.background,
    this.drawerBreakpoint = 1000,
  }) : assert(
         header != null || title != null,
         'Provide either a title or a custom header',
       );

  final List<SidebarDestination> destinations;
  final int selectedIndex;
  final String householdName;
  final Widget child;

  /// Called with the tapped destination index. The drawer is closed first.
  final ValueChanged<int>? onDestinationSelected;

  /// Opens the profile when the sidebar user card is tapped.
  final VoidCallback? onUserTap;

  /// Default page title/subtitle, used when [header] is null.
  final String? title;
  final String? subtitle;

  /// Replaces the default [AppPageHeader] (e.g. the dashboard search bar).
  final Widget? header;

  /// Optional action on the right of the default page header.
  final Widget? headerTrailing;

  final String userName;
  final String userRole;
  final String userInitials;

  /// Optional HTTPS photo of the signed-in user.
  final String? userPhotoUrl;
  final Color backgroundColor;
  final double drawerBreakpoint;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  void _selectDestination(int index) {
    _closeDrawerAndRun(() => widget.onDestinationSelected?.call(index));
  }

  void _selectUser() {
    _closeDrawerAndRun(widget.onUserTap);
  }

  void _closeDrawerAndRun(VoidCallback? action) {
    if (action == null) return;
    if (_scaffoldKey.currentState?.isDrawerOpen ?? false) {
      Navigator.of(context).pop();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) action();
      });
    } else {
      action();
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final bool isWide = constraints.maxWidth >= widget.drawerBreakpoint;
        final Widget sidebar = AppSidebar(
          destinations: widget.destinations,
          selectedIndex: widget.selectedIndex,
          householdName: widget.householdName,
          userName: widget.userName,
          userRole: widget.userRole,
          userInitials: widget.userInitials,
          userPhotoUrl: widget.userPhotoUrl,
          onDestinationSelected: _selectDestination,
          onUserTap: widget.onUserTap == null ? null : _selectUser,
        );

        final Widget header =
            widget.header ??
            AppPageHeader(
              title: widget.title ?? '',
              subtitle: widget.subtitle,
              leading: isWide
                  ? null
                  : IconButton(
                      onPressed: () => _scaffoldKey.currentState?.openDrawer(),
                      icon: const Icon(Icons.menu_rounded),
                      color: AppColors.label,
                      tooltip: 'Меню',
                    ),
              trailing: widget.headerTrailing,
            );

        return Scaffold(
          key: _scaffoldKey,
          backgroundColor: widget.backgroundColor,
          drawer: isWide
              ? null
              : Drawer(
                  width: 260,
                  backgroundColor: Colors.white,
                  shape: const RoundedRectangleBorder(),
                  child: sidebar,
                ),
          body: SafeArea(
            top: true,
            bottom: false,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (isWide) sidebar,
                Expanded(
                  child: Column(
                    children: [
                      header,
                      Expanded(child: widget.child),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
