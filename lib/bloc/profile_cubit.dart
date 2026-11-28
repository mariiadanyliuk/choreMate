// ignore_for_file: prefer_initializing_formals

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../repositories/auth_repository.dart';
import '../repositories/preferences_repository.dart';

/// Profile screen state (personal data, avatar, language and request status).
class ProfileState extends Equatable {
  const ProfileState({
    this.name = 'Марія Данилюк',
    this.email = 'maria@home.ua',
    this.photoUrl,
    this.english = false,
    this.loading = false,
    this.saving = false,
    this.notice,
    this.error,
    this.signedOut = false,
  });

  final String name;
  final String email;
  final String? photoUrl;
  final bool english;
  final bool loading;
  final bool saving;
  final String? notice;
  final String? error;
  final bool signedOut;

  ProfileState copyWith({
    String? name,
    String? email,
    String? photoUrl,
    bool clearPhoto = false,
    bool? english,
    bool? loading,
    bool? saving,
    String? notice,
    String? error,
    bool clearMessages = false,
    bool? signedOut,
  }) {
    return ProfileState(
      name: name ?? this.name,
      email: email ?? this.email,
      photoUrl: clearPhoto ? null : (photoUrl ?? this.photoUrl),
      english: english ?? this.english,
      loading: loading ?? this.loading,
      saving: saving ?? this.saving,
      notice: clearMessages ? null : (notice ?? this.notice),
      error: clearMessages ? null : (error ?? this.error),
      signedOut: signedOut ?? this.signedOut,
    );
  }

  @override
  List<Object?> get props => <Object?>[
    name,
    email,
    photoUrl,
    english,
    loading,
    saving,
    notice,
    error,
    signedOut,
  ];
}

/// BLoC/Cubit for loading and editing the signed-in user's profile.
class ProfileCubit extends Cubit<ProfileState> {
  ProfileCubit({
    required AuthRepository authRepository,
    required PreferencesRepository preferences,
  }) : _authRepository = authRepository,
       _preferences = preferences,
       super(const ProfileState());

  final AuthRepository _authRepository;
  final PreferencesRepository _preferences;

  Future<void> load() async {
    emit(state.copyWith(loading: true, clearMessages: true));
    final bool english = await _preferences.getEnglish();

    final user = _authRepository.currentUser;
    if (user == null) {
      emit(state.copyWith(loading: false, english: english));
      return;
    }

    final String? displayName = user.displayName;
    final String? email = user.email;
    emit(
      state.copyWith(
        loading: false,
        english: english,
        name: displayName == null || displayName.trim().isEmpty
            ? state.name
            : displayName.trim(),
        email: email == null || email.isEmpty ? state.email : email,
        photoUrl: user.photoURL,
      ),
    );
  }

  Future<void> saveProfile({
    required String name,
    required String email,
    String? currentPassword,
  }) async {
    if (state.saving) return;
    emit(state.copyWith(saving: true, clearMessages: true));

    try {
      final user = _authRepository.currentUser;
      final String? accountEmail = user?.email;
      final bool emailChanged =
          accountEmail != null &&
          accountEmail.isNotEmpty &&
          email.toLowerCase() != accountEmail.toLowerCase();

      if (user != null && name != user.displayName) {
        await _authRepository.updateDisplayName(name);
      }
      if (emailChanged) {
        await _authRepository.updateEmail(
          newEmail: email,
          currentPassword: currentPassword ?? '',
        );
      }

      emit(
        state.copyWith(
          saving: false,
          name: name,
          email: email,
          notice: emailChanged
              ? 'Лист для підтвердження надіслано на $email. '
                    'Email оновиться після підтвердження.'
              : 'Зміни збережено',
        ),
      );
    } on AuthException catch (e) {
      emit(state.copyWith(saving: false, error: e.message));
    } catch (_) {
      emit(
        state.copyWith(
          saving: false,
          error: 'Не вдалося зберегти зміни. Спробуйте ще раз.',
        ),
      );
    }
  }

  Future<void> updatePhoto(String url) async {
    if (state.saving) return;
    emit(state.copyWith(saving: true, clearMessages: true));
    try {
      await _authRepository.updatePhotoURL(url);
      emit(
        state.copyWith(
          saving: false,
          photoUrl: url,
          notice: 'Фото профілю оновлено',
        ),
      );
    } on AuthException catch (e) {
      emit(state.copyWith(saving: false, error: e.message));
    } catch (_) {
      emit(
        state.copyWith(
          saving: false,
          error: 'Не вдалося оновити фото. Спробуйте ще раз.',
        ),
      );
    }
  }

  Future<void> clearPhoto() async {
    if (state.saving) return;
    if (state.photoUrl == null) {
      emit(state.copyWith(error: 'Фото профілю відсутнє'));
      return;
    }
    emit(state.copyWith(saving: true, clearMessages: true));
    try {
      await _authRepository.clearPhotoURL();
      emit(
        state.copyWith(
          saving: false,
          clearPhoto: true,
          notice: 'Фото видалено',
        ),
      );
    } on AuthException catch (e) {
      emit(state.copyWith(saving: false, error: e.message));
    } catch (_) {
      emit(
        state.copyWith(
          saving: false,
          error: 'Не вдалося видалити фото. Спробуйте ще раз.',
        ),
      );
    }
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    if (state.saving) return;
    emit(state.copyWith(saving: true, clearMessages: true));
    try {
      await _authRepository.updatePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
      );
      emit(state.copyWith(saving: false, notice: 'Пароль змінено'));
    } on AuthException catch (e) {
      emit(state.copyWith(saving: false, error: e.message));
    } catch (_) {
      emit(
        state.copyWith(
          saving: false,
          error: 'Не вдалося змінити пароль. Спробуйте ще раз.',
        ),
      );
    }
  }

  Future<void> signOut() async {
    if (state.saving) return;
    emit(state.copyWith(saving: true, clearMessages: true));
    try {
      await _authRepository.signOut();
      emit(state.copyWith(saving: false, signedOut: true));
    } on AuthException catch (e) {
      emit(state.copyWith(saving: false, error: e.message));
    } catch (_) {
      emit(
        state.copyWith(
          saving: false,
          error: 'Не вдалося вийти з акаунта. Спробуйте ще раз.',
        ),
      );
    }
  }

  Future<void> setEnglish(bool value) async {
    emit(state.copyWith(english: value));
    await _preferences.setEnglish(value);
  }

  void clearMessages() => emit(state.copyWith(clearMessages: true));
}
