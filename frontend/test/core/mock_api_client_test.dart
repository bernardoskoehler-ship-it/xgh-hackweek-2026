import 'package:devs_web_nexora/core/network/api_exception.dart';
import 'package:devs_web_nexora/core/network/mock/mock_api_client.dart';
import 'package:devs_web_nexora/core/network/mock/mock_config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late MockApiClient api;

  // Banco novo e sem atraso a cada teste
  setUp(() => api = MockApiClient.nexus(config: MockConfig.instant));

  test('login válido devolve token e a usuária Ana', () async {
    final response = await api.post('/auth/login', body: {'email': 'ana@nexus.example', 'password': '123456'});

    expect(response.statusCode, 200);
    final data = response.data! as Map<String, dynamic>;
    expect(data['token'], isNotEmpty);
    expect(data['user'], containsPair('name', 'Ana'));
    expect(data['user'], containsPair('role', 'Dev Júnior'));
    expect(data['user'], containsPair('team', 'Produto'));
  });

  test('login com a senha "erro123" devolve 401', () async {
    final response = await api.post('/auth/login', body: {'email': 'ana@nexus.example', 'password': 'erro123'});

    expect(response.statusCode, 401);
    expect(response.requireData<Map<String, dynamic>>, throwsA(isA<UnauthorizedException>()));
  });

  test('GET /home devolve o resumo da Home', () async {
    final response = await api.get('/home');

    expect(response.statusCode, 200);
    final data = response.data! as Map<String, dynamic>;
    expect(data['userName'], 'Ana');
    expect(data['team'], 'Time Produto');
    expect((data['news'] as List).first, {'title': 'Novo programa de mentoria', 'date': 'Hoje'});
  });

  test('GET /hierarchy devolve pessoas com gestor e vagas abertas', () async {
    final data = (await api.get('/hierarchy')).data! as Map<String, dynamic>;
    final people = data['people'] as List;
    final positions = data['openPositions'] as List;

    expect(people, hasLength(22));
    expect(positions, hasLength(3));
    // Só a CEO não tem gestor
    expect(people.where((p) => p['managerId'] == null), hasLength(1));
    expect(people.every((p) => (p['email'] as String).endsWith('@nexus.com.br')), isTrue);
  });

  test('/employees e /org-chart não existem mais', () async {
    expect((await api.get('/employees')).statusCode, 404);
    expect((await api.get('/org-chart')).statusCode, 404);
  });

  test('rota inexistente devolve 404', () async {
    final response = await api.get('/nao-existe');

    expect(response.statusCode, 404);
    expect(response.ensureSuccess, throwsA(isA<ApiException>().having((e) => e.statusCode, 'statusCode', 404)));
  });

  test('failRate 1 lança NetworkException', () async {
    final offline = MockApiClient.nexus(config: const MockConfig(minDelay: Duration.zero, maxDelay: Duration.zero, failRate: 1));

    expect(() => offline.get('/home'), throwsA(isA<NetworkException>()));
  });
}
