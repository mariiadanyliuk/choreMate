import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/constants/app_colors.dart';
import '../../core/navigation/app_destinations.dart';
import '../../core/widgets/app_avatar_editor.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_choice_button.dart';
import '../../core/widgets/app_danger_zone_card.dart';
import '../../core/widgets/app_page_content.dart';
import '../../core/widgets/app_page_route.dart';
import '../../core/widgets/app_panel_card.dart';
import '../../core/widgets/app_shell.dart';
import '../../core/widgets/custom_text_field.dart';
import '../dashboard/dashboard_screen.dart';
import '../household/household_screen.dart';

/// Profile screen (Figma node 141:3835): photo, personal information,
/// password change and the danger zone in a 576px column.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, this.householdName = 'household name'});

  /// Shown under the logo in the sidebar; forwarded from the dashboard.
  final String householdName;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final TextEditingController _nameController = TextEditingController(
    text: 'Марія Данилюк',
  );
  final TextEditingController _emailController = TextEditingController(
    text: 'maria@home.ua',
  );
  final TextEditingController _currentPasswordController =
      TextEditingController();
  final TextEditingController _newPasswordController = TextEditingController();

  bool _english = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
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

  void _saveProfile() {
    if (_nameController.text.trim().isEmpty ||
        _emailController.text.trim().isEmpty) {
      _showMessage('Заповніть ім’я та email');
      return;
    }
    _showMessage('Зміни збережено');
  }

  void _changePassword() {
    if (_currentPasswordController.text.isEmpty) {
      _showMessage('Введіть поточний пароль');
      return;
    }
    if (_newPasswordController.text.length < 8) {
      _showMessage('Новий пароль має містити щонайменше 8 символів');
      return;
    }
    _currentPasswordController.clear();
    _newPasswordController.clear();
    _showMessage('Пароль змінено');
  }

  void _onDestinationSelected(int index) {
    switch (index) {
      case AppDestination.dashboard:
        Navigator.of(context).pushReplacement(
          AppPageRoute(
            builder: (_) =>
                DashboardScreen(householdName: widget.householdName),
          ),
        );
      case AppDestination.household:
        Navigator.of(context).pushReplacement(
          AppPageRoute(
            builder: (_) =>
                HouseholdScreen(householdName: widget.householdName),
          ),
        );
      case AppDestination.profile:
        break;
      default:
        _showMessage('Розділ у розробці');
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppShell(
      destinations: appSidebarDestinations(),
      selectedIndex: AppDestination.profile,
      householdName: widget.householdName,
      title: 'Профіль',
      subtitle: 'Особиста інформація та налаштування',
      onDestinationSelected: _onDestinationSelected,
      child: AppPageContent(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppPanelCard(
              title: 'Фото профілю',
              child: AppAvatarEditor(
                initials: 'МД',
                prompt: 'Завантажте фото, щоб учасники могли вас впізнати',
                onUpload: () =>
                    _showMessage('Вибір фото буде доступний незабаром'),
                onRemove: () => _showMessage('Фото видалено'),
              ),
            ),
            const SizedBox(height: 24),
            AppPanelCard(
              title: 'Особиста інформація',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  CustomTextField(
                    controller: _nameController,
                    labelText: "Ім'я та прізвище",
                    height: 40,
                    labelColor: AppColors.label,
                    textColor: AppColors.heading,
                    borderColor: AppColors.borderSoft,
                  ),
                  const SizedBox(height: 16),
                  CustomTextField(
                    controller: _emailController,
                    labelText: 'Email',
                    keyboardType: TextInputType.emailAddress,
                    height: 40,
                    labelColor: AppColors.label,
                    textColor: AppColors.heading,
                    borderColor: AppColors.borderSoft,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Мова інтерфейсу',
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: AppColors.label,
                      height: 20 / 14,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: AppChoiceButton(
                          label: '🇺🇦 Українська',
                          selected: !_english,
                          onTap: () => setState(() => _english = false),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: AppChoiceButton(
                          label: '🇬🇧 English',
                          selected: _english,
                          onTap: () => setState(() => _english = true),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: AppButton(
                      label: 'Зберегти зміни',
                      onPressed: _saveProfile,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            AppPanelCard(
              title: 'Зміна пароля',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  CustomTextField(
                    controller: _currentPasswordController,
                    labelText: 'Поточний пароль',
                    hintText: '••••••••',
                    obscureText: true,
                    height: 40,
                    labelColor: AppColors.label,
                    hintColor: AppColors.faint,
                    borderColor: AppColors.borderSoft,
                  ),
                  const SizedBox(height: 16),
                  CustomTextField(
                    controller: _newPasswordController,
                    labelText: 'Новий пароль',
                    hintText: 'Мін. 8 символів',
                    obscureText: true,
                    height: 40,
                    labelColor: AppColors.label,
                    hintColor: AppColors.faint,
                    borderColor: AppColors.borderSoft,
                  ),
                  const SizedBox(height: 16),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: AppButton(
                      label: 'Змінити пароль',
                      background: AppColors.background,
                      foreground: AppColors.heading,
                      borderColor: AppColors.borderSoft,
                      onPressed: _changePassword,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            AppDangerZoneCard(
              description: 'Завершити активні сеанси на інших пристроях',
              actions: [
                AppButton(
                  label: 'Вийти з усіх пристроїв',
                  height: 32,
                  fontSize: 13,
                  horizontalPadding: 12,
                  background: Colors.transparent,
                  foreground: AppColors.primary,
                  borderColor: AppColors.primary,
                  hoverColor: AppColors.primaryLight,
                  onPressed: () => _showMessage('Ви вийшли з усіх пристроїв'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
