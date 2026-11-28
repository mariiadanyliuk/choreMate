import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

import '../constants/app_colors.dart';
import 'user_avatar.dart';

/// One entry in the main [AppSidebar] navigation.
class SidebarDestination {
  const SidebarDestination({
    required this.label,
    required this.glyph,
    this.badgeCount,
  });

  final String label;
  final String glyph;

  /// Optional count shown in the active item's pill (e.g. overdue tasks).
  final int? badgeCount;
}

/// White 260px navigation rail used by the dashboard and by every later
/// signed-in screen (categories, history, household, profile).
class AppSidebar extends StatelessWidget {
  const AppSidebar({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    this.householdName = 'household name',
    this.userName = 'Марія Данилюк',
    this.userRole = 'Адміністратор',
    this.userInitials = 'МД',
    this.userPhotoUrl,
    this.onUserTap,
    this.width = 260,
    this.brandHeaderHeight = 80.8,
  });

  final List<SidebarDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  final String householdName;
  final String userName;
  final String userRole;
  final String userInitials;

  /// Optional HTTPS photo of the signed-in user.
  final String? userPhotoUrl;

  /// Opens the profile when the bottom user card is tapped.
  final VoidCallback? onUserTap;
  final double width;

  /// Height of the brand header box. Match the adjacent page/top bar so the
  /// horizontal dividers line up across the sidebar and content.
  final double brandHeaderHeight;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          right: BorderSide(color: AppColors.borderSoft, width: 0.8),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _BrandHeader(householdName: householdName, height: brandHeaderHeight),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
              child: Column(
                children: [
                  for (int i = 0; i < destinations.length; i++)
                    Padding(
                      padding: EdgeInsets.only(top: i == 0 ? 0 : 2),
                      child: _SidebarButton(
                        destination: destinations[i],
                        selected: i == selectedIndex,
                        onTap: () => onDestinationSelected(i),
                      ),
                    ),
                ],
              ),
            ),
          ),
          _UserCard(
            name: userName,
            role: userRole,
            initials: userInitials,
            photoUrl: userPhotoUrl,
            onTap: onUserTap,
          ),
        ],
      ),
    );
  }
}

class _BrandHeader extends StatelessWidget {
  const _BrandHeader({required this.householdName, required this.height});

  final String householdName;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: AppColors.borderSoft, width: 0.8),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Text('🏠', style: TextStyle(fontSize: 18)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'choreMate',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.heading,
                    height: 20 / 14,
                  ),
                ),
                Text(
                  householdName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    color: AppColors.faint,
                    height: 16.5 / 11,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SidebarButton extends StatelessWidget {
  const _SidebarButton({
    required this.destination,
    required this.selected,
    required this.onTap,
  });

  final SidebarDestination destination;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color foreground = selected ? AppColors.primary : AppColors.label;
    return Material(
      color: selected ? AppColors.primarySoft : Colors.transparent,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              SizedBox(
                width: 20,
                child: Text(
                  destination.glyph,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: selected ? AppColors.primary : AppColors.faint,
                    height: 24 / 16,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  destination.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: foreground,
                    height: 20 / 14,
                  ),
                ),
              ),
              if (destination.badgeCount != null)
                Container(
                  constraints: const BoxConstraints(minWidth: 18),
                  height: 18,
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: AppColors.primarySoftened,
                    borderRadius: BorderRadius.all(Radius.circular(9999)),
                  ),
                  child: Text(
                    '${destination.badgeCount}',
                    style: GoogleFonts.inter(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      height: 14.286 / 10,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _UserCard extends StatelessWidget {
  const _UserCard({
    required this.name,
    required this.role,
    required this.initials,
    this.photoUrl,
    this.onTap,
  });

  final String name;
  final String role;
  final String initials;
  final String? photoUrl;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final Widget content = Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        border: Border(
          top: BorderSide(color: AppColors.borderSoft, width: 0.8),
        ),
      ),
      child: Row(
        children: [
          UserAvatar(initials: initials, size: 36, imageUrl: photoUrl),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.heading,
                    height: 20 / 14,
                  ),
                ),
                Text(
                  role,
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    color: AppColors.faint,
                    height: 16.5 / 11,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );

    if (onTap == null) return content;
    return Material(
      color: Colors.transparent,
      child: InkWell(onTap: onTap, child: content),
    );
  }
}
