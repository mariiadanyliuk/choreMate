import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/constants/app_colors.dart';
import '../../core/widgets/app_logo.dart';

/// Rose brand panel shown on the left of the wide auth screens (login and
/// registration), matching the Figma login layout.
class AuthBrandPanel extends StatelessWidget {
  const AuthBrandPanel({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 480,
      color: AppColors.primary,
      padding: const EdgeInsets.all(48),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AppLogo(onBrand: true),
          const SizedBox(height: 64),
          Text(
            'Організуйте домашні справи разом',
            style: GoogleFonts.inter(
              fontSize: 36,
              fontWeight: FontWeight.w700,
              color: Colors.white,
              height: 45 / 36,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Плануйте завдання, призначайте відповідальних і слідкуйте за виконанням — усе в одному місці.',
            style: GoogleFonts.inter(
              fontSize: 16,
              color: Colors.white.withValues(alpha: 0.7),
              height: 26 / 16,
            ),
          ),
          const Spacer(),
          const _FeatureRow(text: 'Розподіл завдань між членами родини'),
          const SizedBox(height: 16),
          const _FeatureRow(text: 'Чіткі дедлайни та пріоритети'),
          const SizedBox(height: 16),
          const _FeatureRow(text: 'Локальне збереження даних'),
        ],
      ),
    );
  }
}

class _FeatureRow extends StatelessWidget {
  const _FeatureRow({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 20,
          height: 20,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.2),
            shape: BoxShape.circle,
          ),
          child: Text(
            '✓',
            style: GoogleFonts.inter(
              fontSize: 10,
              color: Colors.white.withValues(alpha: 0.8),
              height: 14.286 / 10,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: GoogleFonts.inter(
              fontSize: 14,
              color: Colors.white.withValues(alpha: 0.8),
              height: 20 / 14,
            ),
          ),
        ),
      ],
    );
  }
}
