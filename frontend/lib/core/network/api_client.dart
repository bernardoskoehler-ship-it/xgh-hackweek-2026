import 'api_response.dart';

/// Cliente HTTP do site. Implementações: MockApiClient (hoje) ou a API real.
/// Erros HTTP voltam como [ApiResponse]; falha de rede lança NetworkException.
abstract interface class ApiClient {
  Future<ApiResponse> get(String path);
  Future<ApiResponse> post(String path, {Map<String, dynamic>? body});
  Future<ApiResponse> put(String path, {Map<String, dynamic>? body});
  Future<ApiResponse> delete(String path);
}
