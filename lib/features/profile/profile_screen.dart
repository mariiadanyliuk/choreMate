import 'dart:async';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../bloc/profile_cubit.dart';
import '../../bloc/tasks_cubit.dart';
import '../../core/constants/app_colors.dart';
import '../../core/navigation/app_destinations.dart';
import '../../core/session/current_user.dart';
import '../../core/validation/validators.dart';
import '../../core/widgets/app_avatar_editor.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_choice_button.dart';
import '../../core/widgets/app_danger_zone_card.dart';
import '../../core/widgets/app_page_content.dart';
import '../../core/widgets/app_page_route.dart';
import '../../core/widgets/app_panel_card.dart';
import '../../core/widgets/app_shell.dart';
import '../../core/widgets/custom_text_field.dart';
import '../../repositories/auth_repository.dart';
import '../../repositories/preferences_repository.dart';
import '../../repositories/task_repository.dart';
import '../auth/login_screen.dart';
import '../categories/categories_screen.dart';
import '../dashboard/dashboard_screen.dart';
import '../history/history_screen.dart';
import '../household/household_screen.dart';
import 'avatar_picker_dialog.dart';
import 'confirm_password_dialog.dart';

/// Profile screen (Figma node 141:3835): photo, personal information,
/// password change and the danger zone in a 576px column.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({
    super.key,
    this.householdName = 'household name',
    this.authRepository,
  });

  /// Shown under the logo in the sidebar; forwarded from the dashboard.
  final String householdName;

  /// Injected by tests; production uses the Firebase-backed default.
  final AuthRepository? authRepository;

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

  late final AuthRepository _authRepository =
      widget.authRepository ?? AuthRepository();

  ProfileCubit? _localCubit;
  bool _loaded = false;

  final GlobalKey<FormState> _profileFormKey = GlobalKey<FormState>();
  final GlobalKey<FormState> _passwordFormKey = GlobalKey<FormState>();

  ProfileCubit _resolveCubit() {
    try {
      return context.read<ProfileCubit>();
    } catch (_) {
      return _localCubit ??= ProfileCubit(
        authRepository: _authRepository,
        preferences: PreferencesRepository(),
      );
    }
  }

  @override
  void initState() {
    super.initState();
    final user = _authRepository.currentUser;
    if (user == null) return;

    final String? displayName = user.displayName;
    if (displayName != null && displayName.trim().isNotEmpty) {
      _nameController.text = displayName.trim();
    }
    final String? email = user.email;
    if (email != null && email.isNotEmpty) {
      _emailController.text = email;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loaded) return;
    _loaded = true;
    final ProfileCubit cubit = _resolveCubit();
    cubit.load();
    _watchOverdue();
  }

  /// Live task list for the overdue badge next to «Дашборд» in the sidebar.
  TasksCubit? _localTasksCubit;
  StreamSubscription<TasksState>? _tasksSubscription;
  int _overdueCount = 0;

  void _watchOverdue() {
    TasksCubit tasks;
    try {
      tasks = context.read<TasksCubit>();
    } catch (_) {
      tasks = _localTasksCubit = TasksCubit(
        repository: TaskRepository(),
        preferences: PreferencesRepository(),
      );
    }
    if (!tasks.isLoaded) tasks.load();
    _overdueCount = tasks.state.overdueCount;
    _tasksSubscription = tasks.stream.listen((TasksState state) {
      if (!mounted || state.overdueCount == _overdueCount) return;
      setState(() => _overdueCount = state.overdueCount);
    });
  }

  @override
  void dispose() {
    _tasksSubscription?.cancel();
    _localTasksCubit?.close();
    _nameController.dispose();
    _emailController.dispose();
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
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

  Future<void> _saveProfile() async {
    final ProfileCubit cubit = _resolveCubit();
    if (cubit.state.saving) return;
    if (!(_profileFormKey.currentState?.validate() ?? false)) return;

    final String name = _nameController.text.trim();
    final String email = _emailController.text.trim();

    final String accountEmail =
        _authRepository.currentUser?.email ?? cubit.state.email;
    final bool emailChanged =
        accountEmail.isNotEmpty &&
        email.toLowerCase() != accountEmail.toLowerCase();

    // Changing the login email requires a fresh re-authentication. Reuse the
    // password typed in the «Зміна пароля» card when it is already there,
    // otherwise ask for it in a small dialog.
    String? password;
    if (emailChanged) {
      password = _currentPasswordController.text;
      if (password.isEmpty) {
        password = await showConfirmPasswordDialog(context);
        if (password == null || !mounted) return;
      }
    }

    await cubit.saveProfile(
      name: name,
      email: email,
      currentPassword: password,
    );
    await refreshCurrentUser();
    if (mounted) setState(() {});
  }

  Future<void> _choosePhoto() async {
    final ProfileCubit cubit = _resolveCubit();
    if (cubit.state.saving) return;

    final String? url = await showAvatarPicker(
      context,
      selectedUrl: cubit.state.photoUrl,
    );
    if (url == null || !mounted) return;

    if (url == uploadFromDeviceChoice) {
      await _uploadFromDevice(cubit);
      return;
    }

    await cubit.updatePhoto(url);
    await refreshCurrentUser();
    if (mounted) setState(() {});
  }

  /// Picks an image (gallery / file dialog on the web), uploads it to Cloud
  /// Storage through [ProfileCubit.uploadPhoto] and applies the URL.
  Future<void> _uploadFromDevice(ProfileCubit cubit) async {
    final XFile? file;
    try {
      file = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 85,
      );
    } catch (error) {
      debugPrint('ImagePicker failed: $error');
      // MissingPluginException means the app was hot-restarted after adding
      // image_picker; web plugins are registered only on a full `flutter run`.
      _showMessage(
        error.toString().contains('MissingPlugin') ||
                error.toString().contains('UnimplementedError')
            ? 'Вибір фото недоступний: перезапустіть застосунок повністю'
            : 'Не вдалося відкрити вибір фото: $error',
      );
      return;
    }
    if (file == null || !mounted) return;

    // readAsBytes works on every platform, including the web build where
    // dart:io File is unavailable.
    final Uint8List bytes = await file.readAsBytes();
    await cubit.uploadPhoto(
      bytes: bytes,
      fileName: file.name,
      contentType: file.mimeType,
    );
    await refreshCurrentUser();
    if (mounted) setState(() {});
  }

  Future<void> _removePhoto() async {
    final ProfileCubit cubit = _resolveCubit();
    if (cubit.state.saving) return;

    await cubit.clearPhoto();
    await refreshCurrentUser();
    if (mounted) setState(() {});
  }

  Future<void> _changePassword() async {
    final ProfileCubit cubit = _resolveCubit();
    if (cubit.state.saving) return;
    if (!(_passwordFormKey.currentState?.validate() ?? false)) return;

    await cubit.changePassword(
      currentPassword: _currentPasswordController.text,
      newPassword: _newPasswordController.text,
    );
    if (cubit.state.error == null) {
      _currentPasswordController.clear();
      _newPasswordController.clear();
      // Clearing the fields makes `AutovalidateMode.onUserInteraction`
      // re-validate the now-empty inputs and paint them red right after a
      // successful change. Resetting the form clears those errors until the
      // user starts typing again.
      _passwordFormKey.currentState?.reset();
    }
  }

  Future<void> _signOut() async {
    final ProfileCubit cubit = _resolveCubit();
    if (cubit.state.saving) return;
    await cubit.signOut();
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
      case AppDestination.categories:
        Navigator.of(context).pushReplacement(
          AppPageRoute(
            builder: (_) =>
                CategoriesScreen(householdName: widget.householdName),
          ),
        );
      case AppDestination.history:
        Navigator.of(context).pushReplacement(
          AppPageRoute(
            builder: (_) => HistoryScreen(householdName: widget.householdName),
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
    final ProfileCubit cubit = _resolveCubit();

    return BlocProvider<ProfileCubit>.value(
      value: cubit,
      child: BlocListener<ProfileCubit, ProfileState>(
        listenWhen: (ProfileState previous, ProfileState current) =>
            previous.notice != current.notice ||
            previous.error != current.error ||
            (!previous.signedOut && current.signedOut),
        listener: (BuildContext context, ProfileState state) {
          if (state.notice != null || state.error != null) {
            _showMessage(state.notice ?? state.error!);
            cubit.clearMessages();
          }
          if (state.signedOut) {
            Navigator.of(context).pushAndRemoveUntil(
              AppPageRoute(builder: (_) => const LoginScreen()),
              (route) => false,
            );
          }
        },
        child: BlocBuilder<ProfileCubit, ProfileState>(
          builder: (BuildContext context, ProfileState state) {
            final bool busy = state.saving;
            final String? photoUrl = state.photoUrl;

            return AppShell(
              destinations: appSidebarDestinations(overdueCount: _overdueCount),
              selectedIndex: AppDestination.profile,
              householdName: widget.householdName,
              userName: _nameController.text.trim().isEmpty
                  ? currentUserDisplayName
                  : _nameController.text.trim(),
              userInitials: initialsFromName(_nameController.text),
              userPhotoUrl: photoUrl ?? currentUserPhotoUrl,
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
                        initials: initialsFromName(_nameController.text),
                        imageUrl: photoUrl,
                        prompt:
                            'Завантажте фото, щоб учасники могли вас впізнати',
                        onUpload: _choosePhoto,
                        onRemove: _removePhoto,
                        uploadLabel: state.uploading
                            ? 'Завантаження…'
                            : 'Завантажити фото',
                      ),
                    ),
                    const SizedBox(height: 24),
                    Form(
                      key: _profileFormKey,
                      child: AppPanelCard(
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
                              enabled: !busy,
                              validator: nameValidator,
                              autovalidateMode:
                                  AutovalidateMode.onUserInteraction,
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
                              enabled: !busy,
                              validator: emailValidator,
                              autovalidateMode:
                                  AutovalidateMode.onUserInteraction,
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
                                    selected: !state.english,
                                    onTap: () => cubit.setEnglish(false),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: AppChoiceButton(
                                    label: '🇬🇧 English',
                                    selected: state.english,
                                    onTap: () => cubit.setEnglish(true),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Align(
                              alignment: Alignment.centerLeft,
                              child: AppButton(
                                label: 'Зберегти зміни',
                                onPressed: busy ? null : _saveProfile,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Form(
                      key: _passwordFormKey,
                      child: AppPanelCard(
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
                              enabled: !busy,
                              validator: requiredValidator,
                              autovalidateMode:
                                  AutovalidateMode.onUserInteraction,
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
                              enabled: !busy,
                              validator: (value) => passwordValidator(value),
                              autovalidateMode:
                                  AutovalidateMode.onUserInteraction,
                            ),
                            const SizedBox(height: 16),
                            Align(
                              alignment: Alignment.centerLeft,
                              child: AppButton(
                                label: 'Змінити пароль',
                                background: AppColors.background,
                                foreground: AppColors.heading,
                                borderColor: AppColors.borderSoft,
                                onPressed: busy ? null : _changePassword,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    AppDangerZoneCard(
                      title: 'Керування акаунтом',
                      description: 'Завершити поточний сеанс і вийти з акаунта',
                      actions: [
                        AppButton(
                          label: 'Вийти з акаунта',
                          height: 32,
                          fontSize: 13,
                          horizontalPadding: 12,
                          background: Colors.transparent,
                          foreground: AppColors.primary,
                          borderColor: AppColors.primary,
                          hoverColor: AppColors.primaryLight,
                          onPressed: busy ? null : _signOut,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
