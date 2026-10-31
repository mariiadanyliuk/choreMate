import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/widgets/app_page_route.dart';
import '../../core/widgets/custom_button.dart';
import 'auth_brand_panel.dart';
import 'auth_text_field.dart';
import 'check_email_screen.dart';

const Color _brandColor = Color(0xFFB33F5B);

class ForgotPassScreen extends StatefulWidget {
  const ForgotPassScreen({super.key});

  @override
  State<ForgotPassScreen> createState() => _ForgotPassScreenState();
}

class _ForgotPassScreenState extends State<ForgotPassScreen> {
  final TextEditingController _emailController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  void _onSend() {
    final email = _emailController.text.trim();
    if (email.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Введіть вашу пошту'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    Navigator.push(
      context,
      AppPageRoute(builder: (_) => CheckEmailScreen(email: email)),
    );
  }

  void _onGoBack() {
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final bool isWide = constraints.maxWidth >= 1100;
          final Widget form = _ForgotForm(
            emailController: _emailController,
            onSend: _onSend,
            onGoBack: _onGoBack,
          );

          if (isWide) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const AuthBrandPanel(),
                Expanded(
                  child: Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(32),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 384),
                        child: form,
                      ),
                    ),
                  ),
                ),
              ],
            );
          }

          return Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 384),
                child: form,
              ),
            ),
          );
        },
      ),
    );
  }
}

class _ForgotForm extends StatelessWidget {
  const _ForgotForm({
    required this.emailController,
    required this.onSend,
    required this.onGoBack,
  });

  final TextEditingController emailController;
  final VoidCallback onSend;
  final VoidCallback onGoBack;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Відновлення пароля',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Введіть email, на який буде надіслано інструкції для відновлення пароля',
          style: TextStyle(
            fontSize: 14,
            color: AppColors.textSecondary,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 28),
        AuthTextField(
          controller: emailController,
          hintText: 'maria@home.ua',
          labelText: 'Email',
        ),
        const SizedBox(height: 16),
        CustomButton(text: 'Надіслати', onPressed: onSend),
        const SizedBox(height: 16),
        GestureDetector(
          onTap: onGoBack,
          child: const Center(
            child: Text(
              'Повернутись до входу',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: _brandColor,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
