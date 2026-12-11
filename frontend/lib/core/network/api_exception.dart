import 'api_response.dart';

/// Erro vindo da API (HTTP 4xx/5xx ou resposta inválida).
class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode});

  /// Converte uma resposta de erro na exceção certa.
  factory ApiException.fromResponse(ApiResponse response) {
    final message = response.message ?? 'Erro ${response.statusCode}';
    if (response.statusCode == 401) return UnauthorizedException(message);
    return ApiException(message, statusCode: response.statusCode);
  }

  final String message;

  /// Código HTTP; nulo quando nem houve resposta (ex.: sem rede).
  final int? statusCode;

  @override
  String toString() => 'ApiException($statusCode): $message';
}

/// 401: credenciais inválidas ou sessão expirada.
class UnauthorizedException extends ApiException {
  const UnauthorizedException([super.message = 'Não autorizado']) : super(statusCode: 401);
}

/// Falha de rede: a requisição não chegou ao servidor.
class NetworkException extends ApiException {
  const NetworkException([super.message = 'Falha de rede']);
}
