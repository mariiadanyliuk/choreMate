import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../bloc/auth_cubit.dart';
import '../../core/constants/app_colors.dart';
import '../../core/validation/validators.dart';
import '../../core/widgets/app_page_route.dart';
import '../../core/widgets/custom_button.dart';
import '../../repositories/auth_repository.dart';
import 'auth_brand_panel.dart';
import 'auth_text_field.dart';
import 'check_email_screen.dart';

const Color _brandColor = Color(0xFFB33F5B);

class ForgotPassScreen extends StatefulWidget {
  const ForgotPassScreen({super.key, this.initialEmail, this.authRepository});

  /// Pre-fills the field when the user comes from the login form.
  final String? initialEmail;

  /// Injected by tests; production uses the Firebase-backed default.
  final AuthRepository? authRepository;

  @override
  State<ForgotPassScreen> createState() => _ForgotPassScreenState();
}

class _ForgotPassScreenState extends State<ForgotPassScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _emailController = TextEditingController(
    text: widget.initialEmail ?? '',
  );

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
    _emailController.dispose();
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

  Future<void> _onSend() async {
    final AuthCubit cubit = _resolveCubit();
    if (cubit.state is AuthLoading) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    await cubit.resetPassword(email: _emailController.text.trim());
  }

  void _onGoBack() {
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
            _showMessage(state.message);
            Navigator.push(
              context,
              AppPageRoute(
                builder: (_) => CheckEmailScreen(email: state.email ?? ''),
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
                  final Widget form = _ForgotForm(
                    formKey: _formKey,
                    emailController: _emailController,
                    isLoading: isLoading,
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
          },
        ),
      ),
    );
  }
}

class _ForgotForm extends StatelessWidget {
  const _ForgotForm({
    required this.formKey,
    required this.emailController,
    required this.isLoading,
    required this.onSend,
    required this.onGoBack,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController emailController;
  final bool isLoading;
  final VoidCallback onSend;
  final VoidCallback onGoBack;

  @override
  Widget build(BuildContext context) {
    return Form(
      key: formKey,
      child: Column(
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
            enabled: !isLoading,
            keyboardType: TextInputType.emailAddress,
            validator: emailValidator,
            autovalidateMode: AutovalidateMode.onUserInteraction,
          ),
          const SizedBox(height: 16),
          CustomButton(
            text: 'Надіслати',
            isLoading: isLoading,
            onPressed: onSend,
          ),
          const SizedBox(height: 16),
          GestureDetector(
            onTap: isLoading ? null : onGoBack,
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
      ),
    );
  }
}
