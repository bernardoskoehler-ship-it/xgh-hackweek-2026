import 'api_exception.dart';

/// Converte um erro em mensagem amigável para quem usa o site.
/// [unauthorized] permite trocar o texto do 401 (ex.: no login).
String friendlyErrorMessage(
  Object error, {
  String unauthorized = 'Sua sessão expirou. Entre de novo.',
}) {
  return switch (error) {
    NetworkException() => 'Sem conexão. Tente de novo.',
    UnauthorizedException() => unauthorized,
    ApiException(statusCode: 404) => 'Não encontrado',
    // 400: a API já devolve a mensagem de validação
    ApiException(statusCode: 400, :final message) => message,
    _ => 'Algo deu errado. Tente de novo.',
  };
}
