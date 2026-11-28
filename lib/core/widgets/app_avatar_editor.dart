import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

import '../constants/app_colors.dart';
import 'app_button.dart';
import 'user_avatar.dart';

/// Avatar with a camera badge, a prompt and upload/remove actions.
///
/// Used by the profile «Фото профілю» card and reusable for any later screen
/// that edits a member photo (household members, invite acceptance…).
class AppAvatarEditor extends StatelessWidget {
  const AppAvatarEditor({
    super.key,
    required this.initials,
    required this.prompt,
    required this.onUpload,
    this.uploadLabel = 'Завантажити фото',
    this.onRemove,
    this.removeLabel = 'Видалити',
    this.avatarSize = 48,
    this.cameraSize = 24,
    this.initialsFontSize = 16,
    this.imageUrl,
  });

  final String initials;
  final String prompt;
  final VoidCallback onUpload;
  final String uploadLabel;
  final VoidCallback? onRemove;
  final String removeLabel;
  final double avatarSize;
  final double cameraSize;
  final double initialsFontSize;

  /// Optional HTTPS photo shown instead of [initials].
  final String? imageUrl;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            UserAvatar(
              initials: initials,
              size: avatarSize,
              fontSize: initialsFontSize,
              imageUrl: imageUrl,
            ),
            Positioned(
              right: -4,
              bottom: -4,
              child: Container(
                width: cameraSize,
                height: cameraSize,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 1.6),
                ),
                child: const Text(
                  '📷',
                  style: TextStyle(fontSize: 10, height: 15 / 10),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(width: 20),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                prompt,
                style: GoogleFonts.inter(
                  fontSize: 14,
                  color: AppColors.label,
                  height: 20 / 14,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  AppButton(
                    label: uploadLabel,
                    height: 32,
                    fontSize: 13,
                    horizontalPadding: 12,
                    background: AppColors.background,
                    foreground: AppColors.heading,
                    borderColor: AppColors.borderSoft,
                    onPressed: onUpload,
                  ),
                  if (onRemove != null)
                    AppButton(
                      label: removeLabel,
                      height: 32,
                      fontSize: 13,
                      horizontalPadding: 12,
                      background: Colors.transparent,
                      foreground: AppColors.subtle,
                      hoverColor: const Color(0xFFF2F2F2),
                      hoverForeground: AppColors.heading,
                      onPressed: onRemove,
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
