import '../../../core/network/api_client.dart';
import '../domain/auth_repository.dart';
import '../domain/auth_result.dart';

/// Autenticação via [ApiClient]. Erros HTTP viram ApiException.
class ApiAuthRepository implements AuthRepository {
  const ApiAuthRepository(this._api);

  final ApiClient _api;

  @override
  Future<AuthResult> login({required String email, required String password}) async {
    final response = await _api.post('/auth/login', body: {'email': email, 'password': password});
    return AuthResult.fromJson(response.requireData<Map<String, dynamic>>());
  }

  @override
  Future<AuthResult> signup({required String name, required String email, required String password}) async {
    final response = await _api.post(
      '/auth/signup',
      body: {'name': name, 'email': email, 'password': password},
    );
    return AuthResult.fromJson(response.requireData<Map<String, dynamic>>());
  }

  @override
  Future<void> sendResetLink(String email) async {
    final response = await _api.post('/auth/forgot-password', body: {'email': email});
    response.ensureSuccess();
  }
}
