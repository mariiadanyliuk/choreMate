import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/constants/app_colors.dart';
import '../../core/widgets/app_page_route.dart';
import '../../core/widgets/custom_button.dart';
import '../../core/widgets/link_row.dart';
import '../../core/widgets/screen_heading.dart';
import '../household/onboarding_household_screen.dart';
import 'auth_brand_panel.dart';
import 'auth_text_field.dart';
import 'forgot_password_screen.dart';
import 'register_screen.dart';

// Colors and metrics 
const Color _brandColor = Color(0xFFB33F5B);
const Color _headingColor = Color(0xFF111114);
const Color _labelColor = Color(0xFF3D3D46);
const Color _checkboxBorder = Color(0xFF767676);

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _rememberMe = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _onLogin() {
    Navigator.pushReplacement(
      context,
      AppPageRoute(builder: (_) => const HouseholdOnboardingScreen()),
    );
  }

  void _onGoToRegister() {
    Navigator.push(
      context,
      AppPageRoute(builder: (_) => const RegisterScreen()),
    );
  }

  void _onGoToForgotPassword() {
    Navigator.push(
      context,
      AppPageRoute(builder: (_) => const ForgotPassScreen()),
    );
  }

  void _onToggleRemember() {
    setState(() => _rememberMe = !_rememberMe);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 1100;

          if (isWide) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const AuthBrandPanel(),
                Expanded(
                  child: _LoginPanel(
                    emailController: _emailController,
                    passwordController: _passwordController,
                    rememberMe: _rememberMe,
                    onToggleRemember: _onToggleRemember,
                    onLogin: _onLogin,
                    onGoToRegister: _onGoToRegister,
                    onGoToForgotPassword: _onGoToForgotPassword,
                  ),
                ),
              ],
            );
          }

          return Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(32),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 384),
                child: _LoginForm(
                  emailController: _emailController,
                  passwordController: _passwordController,
                  rememberMe: _rememberMe,
                  onToggleRemember: _onToggleRemember,
                  onLogin: _onLogin,
                  onGoToRegister: _onGoToRegister,
                  onGoToForgotPassword: _onGoToForgotPassword,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _LoginPanel extends StatelessWidget {
  const _LoginPanel({
    required this.emailController,
    required this.passwordController,
    required this.rememberMe,
    required this.onToggleRemember,
    required this.onLogin,
    required this.onGoToRegister,
    required this.onGoToForgotPassword,
  });

  final TextEditingController emailController;
  final TextEditingController passwordController;
  final bool rememberMe;
  final VoidCallback onToggleRemember;
  final VoidCallback onLogin;
  final VoidCallback onGoToRegister;
  final VoidCallback onGoToForgotPassword;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 384),
          child: _LoginForm(
            emailController: emailController,
            passwordController: passwordController,
            rememberMe: rememberMe,
            onToggleRemember: onToggleRemember,
            onLogin: onLogin,
            onGoToRegister: onGoToRegister,
            onGoToForgotPassword: onGoToForgotPassword,
          ),
        ),
      ),
    );
  }
}

class _RememberCheckbox extends StatelessWidget {
  const _RememberCheckbox({required this.value});

  final bool value;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 13,
      height: 13,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: value ? _brandColor : Colors.white,
        borderRadius: BorderRadius.circular(2),
        border: Border.all(
          color: value ? _brandColor : _checkboxBorder,
          width: 1,
        ),
      ),
      child: value
          ? const Icon(Icons.check, size: 9, color: Colors.white)
          : null,
    );
  }
}

class _LoginForm extends StatelessWidget {
  const _LoginForm({
    required this.emailController,
    required this.passwordController,
    required this.rememberMe,
    required this.onToggleRemember,
    required this.onLogin,
    required this.onGoToRegister,
    required this.onGoToForgotPassword,
  });

  final TextEditingController emailController;
  final TextEditingController passwordController;
  final bool rememberMe;
  final VoidCallback onToggleRemember;
  final VoidCallback onLogin;
  final VoidCallback onGoToRegister;
  final VoidCallback onGoToForgotPassword;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const ScreenHeading(title: 'Увійти до акаунту'),
        const SizedBox(height: 4),
        LinkRow(
          prefix: 'Немає акаунту? ',
          action: 'Зареєструватись',
          onAction: onGoToRegister,
        ),
        const SizedBox(height: 32),
        AuthTextField(
          controller: emailController,
          hintText: 'maria@home.ua',
          labelText: 'Email',
          hintColor: _headingColor,
        ),
        const SizedBox(height: authFieldGap),
        AuthTextField(
          controller: passwordController,
          hintText: '••••••••',
          labelText: 'Пароль',
          obscureText: true,
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: GestureDetector(
                  onTap: onToggleRemember,
                  behavior: HitTestBehavior.opaque,
                  child: Padding(
                    padding: const EdgeInsets.all(4),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _RememberCheckbox(value: rememberMe),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            "Запам'ятати мене",
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              color: _labelColor,
                              height: 20 / 14,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              GestureDetector(
                onTap: onGoToForgotPassword,
                behavior: HitTestBehavior.opaque,
                child: Text(
                  'Забули пароль?',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    color: _brandColor,
                    height: 20 / 14,
                  ),
                ),
              ),
            ],
          ),
        ),
        CustomButton(text: 'Увійти', height: 48, onPressed: onLogin),
      ],
    );
  }
}