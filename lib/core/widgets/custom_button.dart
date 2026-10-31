import 'package:flutter/material.dart';

const Color _brandColor = Color(0xFFB33F5B);

class CustomButton extends StatelessWidget {
  const CustomButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.isPrimary = true,
    this.height = 44,
  });

  final String text;
  final VoidCallback? onPressed;
  final bool isPrimary;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: height,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: isPrimary ? _brandColor : Colors.white,
          foregroundColor: isPrimary ? Colors.white : const Color(0xFF1E1E1E),
          elevation: 0,
          side: isPrimary ? null : const BorderSide(color: Color(0xFFE5E5E5)),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        child: Text(
          text,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}