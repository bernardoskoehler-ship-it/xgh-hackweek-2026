import '../api_response.dart';

/// Requisição recebida por um handler mockado.
class MockRequest {
  const MockRequest({
    required this.method,
    required this.path,
    this.params = const {},
    this.body,
  });

  final String method;
  final String path;

  /// Parâmetros da rota, ex.: {id} em /tracks/{id}.
  final Map<String, String> params;

  final Map<String, dynamic>? body;

  /// Lê um campo de texto do corpo (vazio se não existir).
  String field(String name) => (body?[name] as Object?)?.toString().trim() ?? '';
}

/// Atende uma rota da API mockada (método + caminho).
/// Novo endpoint = novo handler; o MockApiClient não muda.
abstract interface class MockHandler {
  /// GET, POST, PUT ou DELETE.
  String get method;

  /// Caminho com parâmetros entre chaves, ex.: /tracks/{id}.
  String get path;

  ApiResponse handle(MockRequest request);
}

/// Handler montado a partir de uma função.
class MockRoute implements MockHandler {
  const MockRoute(this.method, this.path, this._handle);

  @override
  final String method;

  @override
  final String path;

  final ApiResponse Function(MockRequest request) _handle;

  @override
  ApiResponse handle(MockRequest request) => _handle(request);
}
