import 'dart:convert';
import 'dart:math';

import '../api_client.dart';
import '../api_exception.dart';
import '../api_response.dart';
import 'handlers/nexus_handlers.dart';
import 'mock_config.dart';
import 'mock_database.dart';
import 'mock_handler.dart';

/// ApiClient falso: procura o handler pela rota e método e simula a rede.
class MockApiClient implements ApiClient {
  MockApiClient({
    required this._handlers,
    this.config = const MockConfig(),
    Random? random,
  }) : _random = random ?? Random();

  /// Cliente com todos os endpoints do Nexus e dados iniciais em memória.
  factory MockApiClient.nexus({MockConfig config = const MockConfig(), Random? random}) {
    return MockApiClient(handlers: nexusHandlers(MockDatabase()), config: config, random: random);
  }

  final MockConfig config;
  final List<MockHandler> _handlers;
  final Random _random;

  @override
  Future<ApiResponse> get(String path) => _send('GET', path);

  @override
  Future<ApiResponse> post(String path, {Map<String, dynamic>? body}) => _send('POST', path, body);

  @override
  Future<ApiResponse> put(String path, {Map<String, dynamic>? body}) => _send('PUT', path, body);

  @override
  Future<ApiResponse> delete(String path) => _send('DELETE', path);

  Future<ApiResponse> _send(String method, String path, [Map<String, dynamic>? body]) async {
    await Future<void>.delayed(_delay());
    if (config.failRate > 0 && _random.nextDouble() < config.failRate) {
      throw const NetworkException();
    }

    final route = Uri.parse(path).path;
    for (final handler in _handlers) {
      if (handler.method != method) continue;
      final params = _match(handler.path, route);
      if (params == null) continue;

      final response = handler.handle(
        MockRequest(method: method, path: route, params: params, body: _copy(body)),
      );
      // Copia o JSON para quem chamou não alterar o "banco"
      return ApiResponse(statusCode: response.statusCode, data: _copy(response.data), message: response.message);
    }
    return ApiResponse.error(404, 'Rota não encontrada: $method $route');
  }

  // Atraso aleatório entre minDelay e maxDelay
  Duration _delay() {
    final min = config.minDelay.inMilliseconds;
    final range = config.maxDelay.inMilliseconds - min;
    return Duration(milliseconds: min + (range > 0 ? _random.nextInt(range + 1) : 0));
  }

  // Compara /tracks/{id} com /tracks/comunicacao; devolve os parâmetros ou null
  static Map<String, String>? _match(String pattern, String path) {
    final expected = pattern.split('/').where((s) => s.isNotEmpty).toList();
    final actual = path.split('/').where((s) => s.isNotEmpty).toList();
    if (expected.length != actual.length) return null;

    final params = <String, String>{};
    for (var i = 0; i < expected.length; i++) {
      final segment = expected[i];
      if (segment.startsWith('{') && segment.endsWith('}')) {
        params[segment.substring(1, segment.length - 1)] = Uri.decodeComponent(actual[i]);
      } else if (segment != actual[i]) {
        return null;
      }
    }
    return params;
  }

  // Simula a ida e volta em JSON
  static T? _copy<T>(T? value) => value == null ? null : jsonDecode(jsonEncode(value)) as T;
}
