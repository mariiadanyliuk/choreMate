import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../bloc/auth_cubit.dart';
import '../../core/constants/app_colors.dart';
import '../../core/validation/validators.dart';
import '../../core/widgets/app_logo.dart';
import '../../core/widgets/app_page_route.dart';
import '../../core/widgets/custom_button.dart';
import '../../core/widgets/link_row.dart';
import '../../core/widgets/screen_heading.dart';
import '../../repositories/auth_repository.dart';
import '../household/onboarding_household_screen.dart';
import 'auth_brand_panel.dart';
import 'auth_text_field.dart';

// Colors from the Figma design (frame "create account", node 97:85).
const Color _hintColor = Color(0xFF9898A8);

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key, this.authRepository});

  /// Injected by tests; production uses the Firebase-backed default.
  final AuthRepository? authRepository;

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  late final AuthRepository _authRepository =
      widget.authRepository ?? AuthRepository();

  AuthCubit? _localCubit;

  AuthCubit _resolveCubit() {
    try {
      return context.read<AuthCubit>();
    } catch (_) {
      return _localCubit ??= AuthCubit(_authRepository);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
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

  Future<void> _onRegister() async {
    final AuthCubit cubit = _resolveCubit();
    if (cubit.state is AuthLoading) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    await cubit.signUp(
      name: _nameController.text.trim(),
      email: _emailController.text.trim(),
      password: _passwordController.text,
    );
  }

  void _onGoToLogin() {
    Navigator.pop(context);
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
                  final bool isWide = constraints.maxWidth >= 1100;
                  final Widget form = _RegisterForm(
                    formKey: _formKey,
                    nameController: _nameController,
                    emailController: _emailController,
                    passwordController: _passwordController,
                    confirmPasswordController: _confirmPasswordController,
                    isLoading: isLoading,
                    onRegister: _onRegister,
                    onGoToLogin: _onGoToLogin,
                    showLogo: !isWide,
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
                                constraints: const BoxConstraints(
                                  maxWidth: 384,
                                ),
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
                      padding: const EdgeInsets.all(32),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 384),
                        child: form,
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

class _RegisterForm extends StatelessWidget {
  const _RegisterForm({
    required this.formKey,
    required this.nameController,
    required this.emailController,
    required this.passwordController,
    required this.confirmPasswordController,
    required this.isLoading,
    required this.onRegister,
    required this.onGoToLogin,
    this.showLogo = true,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController nameController;
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final TextEditingController confirmPasswordController;
  final bool isLoading;
  final VoidCallback onRegister;
  final VoidCallback onGoToLogin;

  /// The wide layout shows the logo in [AuthBrandPanel], so the form does not
  /// repeat it next to the heading.
  final bool showLogo;

  @override
  Widget build(BuildContext context) {
    return Form(
      key: formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (showLogo) ...[const AppLogo(), const SizedBox(height: 32)],
          const ScreenHeading(title: 'Створити акаунт'),
          const SizedBox(height: 4),
          LinkRow(
            prefix: 'Вже маєте акаунт? ',
            action: 'Увійти',
            onAction: isLoading ? null : onGoToLogin,
          ),
          const SizedBox(height: 32),
          AuthTextField(
            controller: nameController,
            hintText: 'Марія Данилюк',
            labelText: "Ім'я",
            enabled: !isLoading,
            validator: nameValidator,
            autovalidateMode: AutovalidateMode.onUserInteraction,
          ),
          const SizedBox(height: authFieldGap),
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
            hintText: 'Мін. 8 символів',
            labelText: 'Пароль',
            obscureText: true,
            enabled: !isLoading,
            validator: (value) => passwordValidator(value),
            autovalidateMode: AutovalidateMode.onUserInteraction,
          ),
          const SizedBox(height: authFieldGap),
          AuthTextField(
            controller: confirmPasswordController,
            hintText: 'Повторіть пароль',
            labelText: 'Підтвердження пароля',
            obscureText: true,
            enabled: !isLoading,
            validator: (value) =>
                confirmPasswordValidator(value, passwordController.text),
            autovalidateMode: AutovalidateMode.onUserInteraction,
          ),
          const SizedBox(height: 16),
          CustomButton(
            text: 'Зареєструватись',
            height: 48,
            isLoading: isLoading,
            onPressed: onRegister,
          ),
          const SizedBox(height: 24),
          const _FinePrint(),
        ],
      ),
    );
  }
}

/// «Реєструючись, ви погоджуєтесь з Умовами використання та Політикою
/// конфіденційності.» — links underlined per the design.
class _FinePrint extends StatelessWidget {
  const _FinePrint();

  static const TextStyle _base = TextStyle(
    fontSize: 11,
    color: _hintColor,
    height: 17.875 / 11,
  );

  @override
  Widget build(BuildContext context) {
    final underlined = _base.copyWith(decoration: TextDecoration.underline);
    return Text.rich(
      TextSpan(
        style: GoogleFonts.inter(fontSize: 11, color: _hintColor).merge(_base),
        children: [
          const TextSpan(text: 'Реєструючись, ви погоджуєтесь з '),
          TextSpan(text: 'Умовами використання', style: underlined),
          const TextSpan(text: ' та '),
          TextSpan(text: 'Політикою конфіденційності', style: underlined),
        ],
      ),
      textAlign: TextAlign.center,
    );
  }
}
