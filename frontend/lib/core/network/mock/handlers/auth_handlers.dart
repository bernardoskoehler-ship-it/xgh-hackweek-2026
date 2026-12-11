import '../../api_response.dart';
import '../mock_database.dart';
import '../mock_handler.dart';

/// POST /auth/login, /auth/signup e /auth/forgot-password.
List<MockHandler> authHandlers(MockDatabase db) => [
      MockRoute('POST', '/auth/login', (req) {
        final email = req.field('email');
        final password = req.field('password');
        if (!email.contains('@') || password.length < 6) {
          return const ApiResponse.error(400, 'Informe e-mail e senha válidos');
        }
        // Senha reservada para simular credenciais erradas
        if (password == 'erro123') {
          return const ApiResponse.error(401, 'E-mail ou senha incorretos');
        }
        return ApiResponse.ok({
          'token': 'mock-token-${DateTime.now().millisecondsSinceEpoch}',
          'user': {...db.currentUser, 'email': email},
        });
      }),
      MockRoute('POST', '/auth/signup', (req) {
        final name = req.field('name');
        final email = req.field('email');
        if (name.isEmpty || !email.contains('@') || req.field('password').length < 6) {
          return const ApiResponse.error(400, 'Preencha nome, e-mail e senha válidos');
        }
        return ApiResponse.created({
          'token': 'mock-token-${db.newId('u')}',
          'user': {'name': name, 'role': 'Colaborador', 'team': 'Sem time', 'email': email},
        });
      }),
      MockRoute('POST', '/auth/forgot-password', (req) {
        if (!req.field('email').contains('@')) {
          return const ApiResponse.error(400, 'Informe um e-mail válido');
        }
        return const ApiResponse.ok(
          {'sent': true},
          message: 'Enviamos as instruções para o e-mail informado.',
        );
      }),
    ];
