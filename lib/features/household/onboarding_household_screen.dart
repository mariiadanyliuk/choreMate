import 'dart:ui';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/constants/app_colors.dart';
import '../../core/validation/validators.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_modal.dart';
import '../../core/widgets/app_page_route.dart';
import '../../core/widgets/app_section_card.dart';
import '../../core/widgets/custom_text_field.dart';
import '../../models/household.dart';
import '../../repositories/household_repository.dart';
import '../dashboard/dashboard_screen.dart';

/// Household onboarding (Figma node 127:2): the dashboard shell with a
/// blurred scrim and the «Налаштуйте домогосподарство» modal on top.
class HouseholdOnboardingScreen extends StatefulWidget {
  const HouseholdOnboardingScreen({super.key});

  @override
  State<HouseholdOnboardingScreen> createState() =>
      _HouseholdOnboardingScreenState();
}

class _HouseholdOnboardingScreenState extends State<HouseholdOnboardingScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _codeController = TextEditingController();
  final GlobalKey<FormState> _createFormKey = GlobalKey<FormState>();
  final GlobalKey<FormState> _joinFormKey = GlobalKey<FormState>();

  HouseholdRepository? _repository;

  /// True until we know whether the user already has a household, so a
  /// returning user goes straight to the dashboard without the modal.
  bool _checking = true;
  bool _busy = false;

  HouseholdRepository get _households => _repository ??= () {
    try {
      return context.read<HouseholdRepository>();
    } catch (_) {
      return FirestoreHouseholdRepository();
    }
  }();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_repository != null) return;
    _households;
    _restoreHousehold();
  }

  Future<void> _restoreHousehold() async {
    final String? name = await _households.onboardedHouseholdName();
    if (!mounted) return;
    if (name != null && name.isNotEmpty) {
      _openDashboard(name);
      return;
    }
    setState(() => _checking = false);
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
      );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  void _openDashboard(String householdName) {
    Navigator.of(context).pushReplacement(
      AppPageRoute(
        builder: (_) => DashboardScreen(householdName: householdName),
      ),
    );
  }

  Future<void> _onCreate() async {
    if (_busy) return;
    if (!(_createFormKey.currentState?.validate() ?? false)) return;

    final String name = _nameController.text.trim();
    if (!_households.isCloudAvailable) {
      // Offline / tests: keep the previous local-only behaviour.
      _openDashboard(name);
      return;
    }
    setState(() => _busy = true);
    try {
      final Household household = await _households.createHousehold(name);
      if (mounted) _openDashboard(household.name);
    } on HouseholdException catch (e) {
      if (mounted) _showError(e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _onJoin() async {
    if (_busy) return;
    if (!(_joinFormKey.currentState?.validate() ?? false)) return;

    if (!_households.isCloudAvailable) {
      _openDashboard('Сім’я Данилюк');
      return;
    }
    setState(() => _busy = true);
    try {
      final Household household = await _households.joinHousehold(
        _codeController.text,
      );
      if (mounted) _openDashboard(household.name);
    } on HouseholdException catch (e) {
      if (mounted) _showError(e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // The surrounding Scaffold exists so a SnackBar (for example the login
    // confirmation) is drawn above the modal stack instead of behind it.
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const IgnorePointer(child: DashboardScreen()),
          ClipRect(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
              child: Container(color: Colors.black.withValues(alpha: 0.4)),
            ),
          ),
          if (_checking)
            const Center(child: CircularProgressIndicator(color: Colors.white))
          else
            Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: AppModal(
                  title: 'Налаштуйте домогосподарство',
                  subtitle: 'Створіть новий простір або приєднайтеся до родини за запрошенням.',
                  icon: '⌂',
                  width: 768,
                  bodyColor: AppColors.background,
                  child: _SetupSections(
                    nameController: _nameController,
                    codeController: _codeController,
                    createFormKey: _createFormKey,
                    joinFormKey: _joinFormKey,
                    onCreate: _busy ? () {} : _onCreate,
                    onJoin: _busy ? () {} : _onJoin,
                    onNameChanged: (_) => setState(() {}),
                    onCodeChanged: (_) => setState(() {}),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _SetupSections extends StatelessWidget {
  const _SetupSections({
    required this.nameController,
    required this.codeController,
    required this.createFormKey,
    required this.joinFormKey,
    required this.onCreate,
    required this.onJoin,
    required this.onNameChanged,
    required this.onCodeChanged,
  });

  final TextEditingController nameController;
  final TextEditingController codeController;
  final GlobalKey<FormState> createFormKey;
  final GlobalKey<FormState> joinFormKey;
  final VoidCallback onCreate;
  final VoidCallback onJoin;
  final ValueChanged<String> onNameChanged;
  final ValueChanged<String> onCodeChanged;

  @override
  Widget build(BuildContext context) {
    final Widget createSection = AppSectionCard(
      eyebrow: 'Адміністратор',
      eyebrowColor: AppColors.primary,
      title: 'Створити домогосподарство',
      description: 'Додайте назву, а учасників запросите пізніше.',
      child: _SectionForm(
        formKey: createFormKey,
        controller: nameController,
        labelText: 'Назва домогосподарства',
        hintText: 'Наприклад, Сім’я Данилюк',
        buttonLabel: 'Створити',
        validator: requiredValidator,
        onChanged: onNameChanged,
        onPressed: nameController.text.trim().isEmpty ? null : onCreate,
      ),
    );

    final Widget joinSection = AppSectionCard(
      eyebrow: 'Член родини',
      eyebrowColor: AppColors.categoryRust,
      title: 'Приєднатися до наявного',
      description: 'Вставте код або повне посилання-запрошення.',
      child: _SectionForm(
        formKey: joinFormKey,
        controller: codeController,
        labelText: 'Код або посилання',
        hintText: 'DANYLIUK7',
        buttonLabel: 'Приєднатися',
        validator: requiredValidator,
        background: AppColors.background,
        foreground: AppColors.heading,
        borderColor: AppColors.borderSoft,
        onChanged: onCodeChanged,
        onPressed: codeController.text.trim().isEmpty ? null : onJoin,
      ),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 660) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [createSection, const SizedBox(height: 16), joinSection],
          );
        }

        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: createSection),
              const SizedBox(width: 16),
              Expanded(child: joinSection),
            ],
          ),
        );
      },
    );
  }
}

class _SectionForm extends StatelessWidget {
  const _SectionForm({
    required this.formKey,
    required this.controller,
    required this.labelText,
    required this.hintText,
    required this.buttonLabel,
    required this.onChanged,
    required this.onPressed,
    this.validator,
    this.background = AppColors.primary,
    this.foreground = Colors.white,
    this.borderColor,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController controller;
  final String labelText;
  final String hintText;
  final String buttonLabel;
  final ValueChanged<String> onChanged;
  final VoidCallback? onPressed;
  final FormFieldValidator<String>? validator;
  final Color background;
  final Color foreground;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    return Form(
      key: formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          CustomTextField(
            controller: controller,
            labelText: labelText,
            hintText: hintText,
            height: 40,
            labelColor: AppColors.label,
            textColor: AppColors.heading,
            hintColor: AppColors.faint,
            borderColor: AppColors.borderSoft,
            onChanged: onChanged,
            validator: validator,
            autovalidateMode: AutovalidateMode.onUserInteraction,
          ),
          const SizedBox(height: 12),
          AppButton(
            label: buttonLabel,
            expand: true,
            background: background,
            foreground: foreground,
            borderColor: borderColor,
            onPressed: onPressed,
          ),
        ],
      ),
    );
  }
}
