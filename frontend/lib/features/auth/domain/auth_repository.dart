import 'auth_result.dart';

/// Autenticação do site. Qualquer implementação (mock, API real) serve.
abstract interface class AuthRepository {
  Future<AuthResult> login({required String email, required String password});

  Future<AuthResult> signup({required String name, required String email, required String password});

  /// Envia o link de recuperação de senha para o [email].
  Future<void> sendResetLink(String email);
}
