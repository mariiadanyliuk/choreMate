import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../repositories/auth_repository.dart';

/// States of the authentication flow.
sealed class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => const <Object?>[];
}

class AuthInitial extends AuthState {
  const AuthInitial();
}

class AuthLoading extends AuthState {
  const AuthLoading();
}

class AuthSuccess extends AuthState {
  const AuthSuccess(this.message, {this.email});

  final String message;

  /// Used by the forgot-password flow to open the «check email» screen.
  final String? email;

  @override
  List<Object?> get props => <Object?>[message, email];
}

class AuthError extends AuthState {
  const AuthError(this.message);

  final String message;

  @override
  List<Object?> get props => <Object?>[message];
}

/// BLoC/Cubit for registration, login and password recovery.
class AuthCubit extends Cubit<AuthState> {
  AuthCubit(this._repository) : super(const AuthInitial());

  final AuthRepository _repository;

  Future<void> signIn({required String email, required String password}) async {
    if (state is AuthLoading) return;
    emit(const AuthLoading());
    try {
      await _repository.signIn(email: email, password: password);
      emit(const AuthSuccess('Ви успішно увійшли'));
    } on AuthException catch (e) {
      emit(AuthError(e.message));
    } catch (_) {
      emit(
        const AuthError(
          'Не вдалося увійти. Перевірте з’єднання і спробуйте знову.',
        ),
      );
    }
  }

  Future<void> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    if (state is AuthLoading) return;
    emit(const AuthLoading());
    try {
      await _repository.signUp(
        email: email,
        password: password,
        displayName: name,
      );
      emit(const AuthSuccess('Акаунт створено'));
    } on AuthException catch (e) {
      emit(AuthError(e.message));
    } catch (_) {
      emit(const AuthError('Не вдалося створити акаунт. Спробуйте ще раз.'));
    }
  }

  Future<void> resetPassword({required String email}) async {
    if (state is AuthLoading) return;
    emit(const AuthLoading());
    try {
      await _repository.resetPassword(email: email);
      emit(
        AuthSuccess('Лист із інструкціями надіслано на $email', email: email),
      );
    } on AuthException catch (e) {
      emit(AuthError(e.message));
    } catch (_) {
      emit(const AuthError('Не вдалося надіслати лист. Спробуйте ще раз.'));
    }
  }

  Future<void> signOut() async {
    if (state is AuthLoading) return;
    emit(const AuthLoading());
    try {
      await _repository.signOut();
      emit(const AuthInitial());
    } on AuthException catch (e) {
      emit(AuthError(e.message));
    } catch (_) {
      emit(const AuthError('Не вдалося вийти з акаунта. Спробуйте ще раз.'));
    }
  }

  void reset() => emit(const AuthInitial());
}
