import 'package:material_ui/material_ui.dart';

import '../constants/app_colors.dart';

/// Circular avatar used in the nav user card, the top bar, on task cards and
/// in the profile editor.
///
/// Shows [imageUrl] when it is set and falls back to the [initials] placeholder
/// if the URL is empty, fails to load, or the image is still loading.
class UserAvatar extends StatelessWidget {
  const UserAvatar({
    super.key,
    required this.initials,
    this.size = 36,
    this.background = AppColors.primarySoft,
    this.foreground = AppColors.primary,
    this.fontSize,
    this.imageUrl,
  });

  final String initials;
  final double size;
  final Color background;
  final Color foreground;

  /// Optional explicit type size (profile uses 16 inside the 48px avatar).
  final double? fontSize;

  /// Optional HTTPS photo. When null the initials placeholder is used.
  final String? imageUrl;

  @override
  Widget build(BuildContext context) {
    final bool hasPhoto = imageUrl != null && imageUrl!.trim().isNotEmpty;

    return Container(
      width: size,
      height: size,
      clipBehavior: Clip.antiAlias,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: background, shape: BoxShape.circle),
      child: hasPhoto ? _photo() : _initials(),
    );
  }

  Widget _photo() {
    return Image.network(
      imageUrl!,
      width: size,
      height: size,
      fit: BoxFit.cover,
      // Firebase Storage URLs have no CORS headers by default; on the web
      // fall back to a plain <img> element instead of failing.
      webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
      errorBuilder: (context, error, stackTrace) => _initials(),
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return _initials();
      },
    );
  }

  Widget _initials() {
    final double resolvedFontSize = fontSize ?? (size < 26 ? 10 : 13);
    return Text(
      initials,
      style: TextStyle(
        fontSize: resolvedFontSize,
        fontWeight: FontWeight.w600,
        color: foreground,
      ),
    );
  }
}
