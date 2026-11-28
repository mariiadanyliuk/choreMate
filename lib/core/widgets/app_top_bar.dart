import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

import '../constants/app_colors.dart';
import 'user_avatar.dart';

/// White top bar from the Figma dashboard: task search, language switcher
/// and the signed-in user's avatar. Reused across all signed-in screens.
class AppTopBar extends StatelessWidget {
  const AppTopBar({
    super.key,
    this.searchHint = 'Пошук завдань...',
    this.language = 'UA',
    this.initials = 'МД',
    this.photoUrl,
    this.searchController,
    this.onSearchChanged,
    this.leading,
    this.onAvatarTap,
  });

  final String searchHint;
  final String language;
  final String initials;

  /// Optional HTTPS photo of the signed-in user.
  final String? photoUrl;
  final TextEditingController? searchController;
  final ValueChanged<String>? onSearchChanged;

  /// Optional menu button shown on narrow screens.
  final Widget? leading;

  /// Opens the profile when the avatar is tapped.
  final VoidCallback? onAvatarTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(color: AppColors.borderSoft, width: 0.8),
        ),
      ),
      child: Row(
        children: [
          if (leading != null) ...[leading!, const SizedBox(width: 8)],
          Expanded(
            child: Container(
              height: 36,
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.borderSoft, width: 0.8),
              ),
              child: Row(
                children: [
                  const SizedBox(width: 12),
                  Text(
                    '🔍',
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      color: AppColors.faint,
                      height: 20 / 14,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: TextField(
                      controller: searchController,
                      onChanged: onSearchChanged,
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        color: AppColors.heading,
                      ),
                      cursorColor: AppColors.primary,
                      decoration: InputDecoration(
                        isDense: true,
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.zero,
                        hintText: searchHint,
                        hintStyle: GoogleFonts.inter(
                          fontSize: 14,
                          color: AppColors.heading.withValues(alpha: 0.5),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                ],
              ),
            ),
          ),
          const SizedBox(width: 12),
          Container(
            height: 36,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.borderSoft, width: 0.8),
            ),
            child: Text(
              language,
              style: GoogleFonts.inter(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.subtle,
                height: 20 / 14,
              ),
            ),
          ),
          const SizedBox(width: 8),
          if (onAvatarTap != null)
            Semantics(
              button: true,
              label: 'Профіль',
              child: InkWell(
                onTap: onAvatarTap,
                customBorder: const CircleBorder(),
                child: UserAvatar(
                  initials: initials,
                  size: 28,
                  imageUrl: photoUrl,
                ),
              ),
            )
          else
            UserAvatar(initials: initials, size: 28, imageUrl: photoUrl),
        ],
      ),
    );
  }
}
