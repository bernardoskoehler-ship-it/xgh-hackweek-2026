import 'api_exception.dart';

/// Resposta de uma chamada à API: código HTTP, corpo (JSON) e mensagem.
class ApiResponse {
  const ApiResponse({required this.statusCode, this.data, this.message});

  /// 200 OK com o corpo [data].
  const ApiResponse.ok(this.data, {this.message}) : statusCode = 200;

  /// 201 Created com o recurso criado.
  const ApiResponse.created(this.data, {this.message}) : statusCode = 201;

  /// Resposta de erro com código e mensagem.
  const ApiResponse.error(this.statusCode, this.message) : data = null;

  final int statusCode;
  final Object? data;
  final String? message;

  bool get isSuccess => statusCode >= 200 && statusCode < 300;

  /// Devolve [data] já no tipo esperado, ou lança a [ApiException] do erro HTTP.
  T requireData<T>() {
    if (!isSuccess) throw ApiException.fromResponse(this);
    final body = data;
    if (body is T) return body;
    throw ApiException('Resposta inválida da API', statusCode: statusCode);
  }

  /// Só confere se deu certo (para respostas sem corpo útil).
  void ensureSuccess() {
    if (!isSuccess) throw ApiException.fromResponse(this);
  }
}
