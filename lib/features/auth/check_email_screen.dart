import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/constants/app_colors.dart';
import '../../core/widgets/custom_button.dart';
import '../../core/widgets/icon_badge.dart';
import '../../core/widgets/screen_heading.dart';
import 'auth_brand_panel.dart';

// Colors from the Figma design (frame "check email - password change", 103:146).
const Color _paragraphColor = Color(0xFF6E6E7E);

class CheckEmailScreen extends StatelessWidget {
  const CheckEmailScreen({super.key, required this.email});

  final String email;

  void _onBackToLogin(BuildContext context) {
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final Widget content = Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 384),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: IconBadge(
                  size: 64,
                  child: Text(
                    '✉',
                    style: GoogleFonts.inter(
                      fontSize: 24,
                      color: badgeCreamForeground,
                      height: 32 / 24,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              const ScreenHeading(
                title: 'Перевірте пошту',
                align: TextAlign.center,
              ),
              Padding(
                padding: const EdgeInsets.only(top: 12, bottom: 32),
                child: Text.rich(
                  TextSpan(
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      color: _paragraphColor,
                      height: 22.75 / 14,
                    ),
                    children: [
                      const TextSpan(
                        text: 'Ми надіслали інструкції для відновлення пароля на ',
                      ),
                      TextSpan(
                        text: email,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      const TextSpan(
                        text: '. Перевірте вхідні та папку "Спам".',
                      ),
                    ],
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              CustomButton(
                text: 'Повернутись до входу',
                height: 40,
                onPressed: () => _onBackToLogin(context),
              ),
            ],
          ),
        ),
      ),
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      body: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth >= 1100) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const AuthBrandPanel(),
                Expanded(child: content),
              ],
            );
          }
          return content;
        },
      ),
    );
  }
}
