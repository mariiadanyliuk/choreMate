import 'package:material_ui/material_ui.dart';

const Color _brandColor = Color(0xFFB33F5B);

class CustomButton extends StatelessWidget {
  const CustomButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.isPrimary = true,
    this.height = 44,
    this.isLoading = false,
  });

  final String text;
  final VoidCallback? onPressed;
  final bool isPrimary;
  final double height;

  /// Shows a spinner instead of the label and ignores taps while an async
  /// action is running. The button keeps its size so the layout never jumps.
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final Color foreground = isPrimary ? Colors.white : const Color(0xFF1E1E1E);

    return SizedBox(
      width: double.infinity,
      height: height,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: isPrimary ? _brandColor : Colors.white,
          foregroundColor: foreground,
          disabledBackgroundColor: isPrimary
              ? _brandColor.withValues(alpha: 0.6)
              : Colors.white,
          disabledForegroundColor: foreground.withValues(alpha: 0.6),
          elevation: 0,
          side: isPrimary ? null : const BorderSide(color: Color(0xFFE5E5E5)),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        child: isLoading
            ? SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    isPrimary ? Colors.white : _brandColor,
                  ),
                ),
              )
            : Text(
                text,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
      ),
    );
  }
}
