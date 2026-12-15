import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

part 'auth_repository.g.dart';

class AppAuthException implements Exception {
  const AppAuthException(this.message);

  final String message;

  @override
  String toString() => message;
}

@riverpod
AuthRepository authRepository(Ref ref) {
  return AuthRepository(Supabase.instance.client.auth);
}

class AuthRepository {
  const AuthRepository(this._auth);

  final GoTrueClient _auth;

  Future<void> signIn({required String email, required String password}) async {
    try {
      await _auth.signInWithPassword(email: email, password: password);
    } on AuthException catch (error) {
      throw AppAuthException(_mapError(error.message));
    }
  }

  /// Returns true when a session was created immediately; false when the
  /// project requires email confirmation before the first login.
  Future<bool> signUp({
    required String email,
    required String password,
    required String displayName,
  }) async {
    try {
      final response = await _auth.signUp(
        email: email,
        password: password,
        data: {'display_name': displayName},
      );
      return response.session != null;
    } on AuthException catch (error) {
      throw AppAuthException(_mapError(error.message));
    }
  }

  Future<void> resetPassword({required String email}) async {
    try {
      await _auth.resetPasswordForEmail(email);
    } on AuthException catch (error) {
      throw AppAuthException(_mapError(error.message));
    }
  }

  Future<void> signOut() => _auth.signOut();

  String _mapError(String message) {
    final normalized = message.toLowerCase();
    if (normalized.contains('invalid login credentials')) {
      return 'Неверный email или пароль';
    }
    if (normalized.contains('user already registered')) {
      return 'Аккаунт с таким email уже существует';
    }
    if (normalized.contains('email not confirmed')) {
      return 'Подтверди email по ссылке из письма';
    }
    if (normalized.contains('password should be at least')) {
      return 'Пароль должен быть минимум 6 символов';
    }
    if (normalized.contains('rate limit') || normalized.contains('too many')) {
      return 'Слишком много попыток — попробуй позже';
    }
    if (normalized.contains('unable to validate email') ||
        normalized.contains('invalid email')) {
      return 'Похоже, это не email — проверь адрес';
    }
    if (normalized.contains('signup requires a valid password')) {
      return 'Пароль должен быть минимум 6 символов';
    }
    return message;
  }
}
