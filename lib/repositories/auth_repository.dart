import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:http/http.dart' as http;

/// Authentication failure carrying a message that is ready to show to the user
class AuthException implements Exception {
  const AuthException(this.message, {this.code});

  final String message;
  final String? code;

  @override
  String toString() => message;
}

class AuthRepository {
  // ignore: prefer_initializing_formals  // ignore: prefer_initializing_formals
  AuthRepository({FirebaseAuth? firebaseAuth}) : _firebaseAuth = firebaseAuth;

  FirebaseAuth? _firebaseAuth;

  FirebaseAuth get _auth => _firebaseAuth ??= FirebaseAuth.instance;

  User? get currentUser {
    try {
      return _auth.currentUser;
    } catch (_) {
      return null;
    }
  }

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  Future<void> signUp({
    required String email,
    required String password,
    String? displayName,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final String? name = displayName?.trim();
      if (name != null && name.isNotEmpty) {
        await credential.user?.updateDisplayName(name);
        await credential.user?.reload();
      }
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  Future<void> signIn({required String email, required String password}) async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  Future<void> resetPassword({required String email}) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  /// Changes the password of the signed-in user.
  Future<void> updatePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final User? user = currentUser;
    if (user == null) {
      throw const AuthException('Користувач не авторизований.');
    }

    final String? email = user.email;
    if (email == null || email.isEmpty) {
      throw const AuthException(
        'У цього акаунта немає email для повторного входу.',
      );
    }
    if (currentPassword.isEmpty) {
      throw const AuthException('Введіть поточний пароль.');
    }

    // Verify the active password. This is required by Firebase to change the password.
    try {
      final AuthCredential credential = EmailAuthProvider.credential(
        email: email,
        password: currentPassword,
      );
      await user.reauthenticateWithCredential(credential);
    } on FirebaseAuthException catch (e) {
      if (e.code == 'wrong-password' || e.code == 'invalid-credential') {
        throw const AuthException(
          'Поточний пароль введено неправильно.',
          code: 'wrong-password',
        );
      }
      throw _handleAuthException(e);
    }

    try {
      await user.updatePassword(newPassword);
    } on FirebaseAuthException catch (e) {
      if (e.code == 'requires-recent-login') {
        try {
          final AuthCredential credential = EmailAuthProvider.credential(
            email: email,
            password: currentPassword,
          );
          await user.reauthenticateWithCredential(credential);
          await user.updatePassword(newPassword);
          return;
        } on FirebaseAuthException catch (retryError) {
          throw _handleAuthException(retryError);
        }
      }
      throw _handleAuthException(e);
    }
  }

  /// Saves the display name on the signed-in account so it survives the session (and shows up in the dashboard user card).
  Future<void> updateDisplayName(String displayName) async {
    final User? user = currentUser;
    if (user == null) {
      throw const AuthException('Користувач не авторизований.');
    }
    final String name = displayName.trim();
    if (name.isEmpty) {
      throw const AuthException('Ім’я не може бути порожнім.');
    }

    try {
      await user.updateDisplayName(name);
      await user.reload();
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  /// Requests an email change, verifying [currentPassword] first.
  Future<void> updateEmail({
    required String newEmail,
    required String currentPassword,
  }) async {
    final User? user = currentUser;
    if (user == null) {
      throw const AuthException('Користувач не авторизований.');
    }

    final String email = newEmail.trim();
    if (email.isEmpty) {
      throw const AuthException('Введіть email.');
    }
    if (email == user.email) return;

    final String? accountEmail = user.email;
    if (accountEmail == null || accountEmail.isEmpty) {
      throw const AuthException('У цього акаунта немає email.');
    }
    if (currentPassword.isEmpty) {
      throw const AuthException('Введіть поточний пароль.');
    }

    try {
      final AuthCredential credential = EmailAuthProvider.credential(
        email: accountEmail,
        password: currentPassword,
      );
      await user.reauthenticateWithCredential(credential);
    } on FirebaseAuthException catch (e) {
      if (e.code == 'wrong-password' || e.code == 'invalid-credential') {
        throw const AuthException(
          'Поточний пароль введено неправильно.',
          code: 'wrong-password',
        );
      }
      throw _handleAuthException(e);
    }

    try {
      await user.verifyBeforeUpdateEmail(email);
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  /// Saves an HTTPS avatar URL on the signed-in account.
  Future<void> updatePhotoURL(String photoUrl) async {
    final User? user = currentUser;
    if (user == null) {
      throw const AuthException('Користувач не авторизований.');
    }
    if (!photoUrl.startsWith('https://')) {
      throw const AuthException('Посилання на фото має починатися з https://.');
    }

    try {
      await user.updatePhotoURL(photoUrl);
      await user.reload();
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  /// Removes the avatar from the signed-in account.
  Future<void> clearPhotoURL() async {
    final User? user = currentUser;
    if (user == null) {
      throw const AuthException('Користувач не авторизований.');
    }

    try {
      final String? idToken = await user.getIdToken();
      final String apiKey = Firebase.app().options.apiKey;
      if (idToken == null || idToken.isEmpty || apiKey.isEmpty) {
        throw const AuthException(
          'Не вдалося видалити фото. Спробуйте ще раз.',
        );
      }

      final http.Response response = await http.post(
        Uri.parse(
          'https://identitytoolkit.googleapis.com/v1/accounts:update'
          '?key=$apiKey',
        ),
        headers: const <String, String>{'Content-Type': 'application/json'},
        body: jsonEncode(<String, Object>{
          'idToken': idToken,
          'deleteAttribute': <String>['PHOTO_URL'],
          'returnSecureToken': true,
        }),
      );

      if (response.statusCode != 200) {
        throw const AuthException(
          'Не вдалося видалити фото. Спробуйте ще раз.',
        );
      }

      await user.reload();
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    } on AuthException {
      rethrow;
    } catch (_) {
      throw const AuthException('Не вдалося видалити фото. Спробуйте ще раз.');
    }
  }

  AuthException _handleAuthException(FirebaseAuthException e) {
    return AuthException(_messageFor(e), code: e.code);
  }

  String _messageFor(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'Користувача з таким email не знайдено.';
      case 'wrong-password':
      case 'invalid-credential':
        return 'Невірно вказано email або пароль.';
      case 'invalid-email':
        return 'Некоректний формат електронної пошти.';
      case 'email-already-in-use':
      case 'credential-already-in-use':
        return 'Обліковий запис із цим email вже існує.';
      case 'weak-password':
        return 'Пароль занадто простий. Використовуйте щонайменше 6 символів.';
      case 'missing-password':
        return 'Введіть пароль.';
      case 'requires-recent-login':
        return 'Сесія застаріла. Для зміни пароля потрібно повторно увійти.';
      case 'too-many-requests':
        return 'Забагато невдалих спроб. Зачекайте трохи і спробуйте знову.';
      case 'user-disabled':
        return 'Цей обліковий запис заблоковано.';
      case 'operation-not-allowed':
        return 'Цей спосіб входу наразі недоступний.';
      case 'network-request-failed':
        return 'Немає з’єднання з мережею. Перевірте інтернет і спробуйте знову.';
      case 'invalid-action-code':
      case 'expired-action-code':
        return 'Посилання для відновлення пароля недійсне або прострочене.';
      case 'account-exists-with-different-credential':
        return 'Акаунт із цим email уже створено іншим способом входу.';
      default:
        return 'Сталася помилка автентифікації. Спробуйте ще раз.';
    }
  }
}
