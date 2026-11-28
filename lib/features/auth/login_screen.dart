import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../bloc/auth_cubit.dart';
import '../../core/constants/app_colors.dart';
import '../../core/validation/validators.dart';
import '../../core/widgets/app_page_route.dart';
import '../../core/widgets/custom_button.dart';
import '../../core/widgets/link_row.dart';
import '../../core/widgets/screen_heading.dart';
import '../../repositories/auth_repository.dart';
import '../household/onboarding_household_screen.dart';
import 'auth_brand_panel.dart';
import 'auth_text_field.dart';
import 'forgot_password_screen.dart';
import 'register_screen.dart';

// Colors and metrics
const Color _brandColor = Color(0xFFB33F5B);
const Color _labelColor = Color(0xFF3D3D46);
const Color _checkboxBorder = Color(0xFF767676);

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, this.authRepository});

  /// Injected by tests; production uses the Firebase-backed default.
  final AuthRepository? authRepository;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  late final AuthRepository _authRepository =
      widget.authRepository ?? AuthRepository();

  AuthCubit? _localCubit;

  bool _rememberMe = false;

  AuthCubit _resolveCubit() {
    try {
      return context.read<AuthCubit>();
    } catch (_) {
      return _localCubit ??= AuthCubit(_authRepository);
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _localCubit?.close();
    super.dispose();
  }

  void _showMessage(String message) {
    FocusScope.of(context).unfocus();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
      );
  }

  Future<void> _onLogin() async {
    final AuthCubit cubit = _resolveCubit();
    if (cubit.state is AuthLoading) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    await cubit.signIn(
      email: _emailController.text.trim(),
      password: _passwordController.text,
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
      AppPageRoute(
        builder: (_) =>
            ForgotPassScreen(initialEmail: _emailController.text.trim()),
      ),
    );
  }

  void _onToggleRemember() {
    setState(() => _rememberMe = !_rememberMe);
  }

  @override
  Widget build(BuildContext context) {
    final AuthCubit cubit = _resolveCubit();

    return BlocProvider<AuthCubit>.value(
      value: cubit,
      child: BlocListener<AuthCubit, AuthState>(
        listenWhen: (AuthState previous, AuthState current) =>
            current is AuthSuccess || current is AuthError,
        listener: (BuildContext context, AuthState state) {
          if (state is AuthSuccess) {
            final ScaffoldMessengerState messenger = ScaffoldMessenger.of(
              context,
            );
            Navigator.pushReplacement(
              context,
              AppPageRoute(builder: (_) => const HouseholdOnboardingScreen()),
            );
            messenger
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  content: Text(state.message),
                  behavior: SnackBarBehavior.floating,
                ),
              );
          } else if (state is AuthError) {
            _showMessage(state.message);
          }
        },
        child: BlocBuilder<AuthCubit, AuthState>(
          buildWhen: (AuthState previous, AuthState current) =>
              (previous is AuthLoading) != (current is AuthLoading),
          builder: (BuildContext context, AuthState state) {
            final bool isLoading = state is AuthLoading;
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
                            formKey: _formKey,
                            emailController: _emailController,
                            passwordController: _passwordController,
                            rememberMe: _rememberMe,
                            isLoading: isLoading,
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
                          formKey: _formKey,
                          emailController: _emailController,
                          passwordController: _passwordController,
                          rememberMe: _rememberMe,
                          isLoading: isLoading,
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
          },
        ),
      ),
    );
  }
}

class _LoginPanel extends StatelessWidget {
  const _LoginPanel({
    required this.formKey,
    required this.emailController,
    required this.passwordController,
    required this.rememberMe,
    required this.isLoading,
    required this.onToggleRemember,
    required this.onLogin,
    required this.onGoToRegister,
    required this.onGoToForgotPassword,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final bool rememberMe;
  final bool isLoading;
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
            formKey: formKey,
            emailController: emailController,
            passwordController: passwordController,
            rememberMe: rememberMe,
            isLoading: isLoading,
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
    required this.formKey,
    required this.emailController,
    required this.passwordController,
    required this.rememberMe,
    required this.isLoading,
    required this.onToggleRemember,
    required this.onLogin,
    required this.onGoToRegister,
    required this.onGoToForgotPassword,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final bool rememberMe;
  final bool isLoading;
  final VoidCallback onToggleRemember;
  final VoidCallback onLogin;
  final VoidCallback onGoToRegister;
  final VoidCallback onGoToForgotPassword;

  @override
  Widget build(BuildContext context) {
    return Form(
      key: formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const ScreenHeading(title: 'Увійти до акаунту'),
          const SizedBox(height: 4),
          LinkRow(
            prefix: 'Немає акаунту? ',
            action: 'Зареєструватись',
            onAction: isLoading ? null : onGoToRegister,
          ),
          const SizedBox(height: 32),
          AuthTextField(
            controller: emailController,
            hintText: 'maria@home.ua',
            labelText: 'Email',
            enabled: !isLoading,
            keyboardType: TextInputType.emailAddress,
            validator: emailValidator,
            autovalidateMode: AutovalidateMode.onUserInteraction,
          ),
          const SizedBox(height: authFieldGap),
          AuthTextField(
            controller: passwordController,
            hintText: '••••••••',
            labelText: 'Пароль',
            obscureText: true,
            enabled: !isLoading,
            validator: (value) =>
                requiredValidator(value, message: 'Введіть пароль'),
            autovalidateMode: AutovalidateMode.onUserInteraction,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: GestureDetector(
                    onTap: isLoading ? null : onToggleRemember,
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
                  onTap: isLoading ? null : onGoToForgotPassword,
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
          CustomButton(
            text: 'Увійти',
            height: 48,
            isLoading: isLoading,
            onPressed: onLogin,
          ),
        ],
      ),
    );
  }
}
