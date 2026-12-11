import 'package:devs_web_nexora/features/auth/presentation/login_screen.dart';
import 'package:devs_web_nexora/features/home/presentation/home_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_site.dart';

void main() {
  testWidgets('rota protegida sem login redireciona para /login', (tester) async {
    await pumpSite(tester, initialRoute: '/inicio');
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(currentRoute(tester), '/login');
  });

  testWidgets('entrar leva a /inicio', (tester) async {
    final session = await pumpSite(tester, initialRoute: '/login');
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(EditableText).at(0), 'ana@nexus.example');
    await tester.enterText(find.byType(EditableText).at(1), '123456');
    await tester.tap(find.text('Entrar').last);
    await tester.pumpAndSettle();

    expect(session.isLoggedIn, isTrue);
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(currentRoute(tester), '/inicio');
  });

  testWidgets('senha "erro123" mostra "E-mail ou senha incorretos"', (tester) async {
    await pumpSite(tester, initialRoute: '/login');
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(EditableText).at(0), 'ana@nexus.example');
    await tester.enterText(find.byType(EditableText).at(1), 'erro123');
    await tester.tap(find.text('Entrar').last);
    await tester.pumpAndSettle();

    expect(find.text('E-mail ou senha incorretos'), findsOneWidget);
    expect(currentRoute(tester), '/login');
  });

  testWidgets('validação mostra os erros nos campos', (tester) async {
    await pumpSite(tester, initialRoute: '/login');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Entrar').last);
    await tester.pump();
    expect(find.text('Informe um e-mail válido'), findsOneWidget);
    expect(find.text('A senha deve ter 6 caracteres ou mais'), findsOneWidget);
  });

  testWidgets('sessão salva abre direto a página da URL (F5)', (tester) async {
    await pumpSite(tester, initialRoute: '/pdi', loggedIn: true);
    await tester.pumpAndSettle();
    expect(currentRoute(tester), '/pdi');
    expect(find.text('ana.souza@nexus.com.br'), findsOneWidget);
  });

  testWidgets('URL inválida mostra a 404 e "Ir para o início" funciona', (tester) async {
    await pumpSite(tester, initialRoute: '/nao-existe', loggedIn: true);
    await tester.pumpAndSettle();
    expect(find.text('Página não encontrada'), findsOneWidget);
    expect(currentRoute(tester), '/nao-existe');

    await tester.tap(find.text('Ir para o início'));
    await tester.pumpAndSettle();
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('links do login abrem /recuperar-senha e voltar retorna', (tester) async {
    await pumpSite(tester, initialRoute: '/login');
    await tester.pumpAndSettle();

    await tester.tap(find.text('Esqueceu a senha?'));
    await tester.pumpAndSettle();
    expect(currentRoute(tester), '/recuperar-senha');

    await tester.tap(find.text('Voltar para o login'));
    await tester.pumpAndSettle();
    expect(currentRoute(tester), '/login');
  });

  testWidgets('título da aba acompanha a página', (tester) async {
    final titles = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'SystemChrome.setApplicationSwitcherDescription') {
        titles.add((call.arguments as Map)['label'] as String);
      }
      return null;
    });
    addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));

    await pumpSite(tester, initialRoute: '/inicio', loggedIn: true);
    await tester.pumpAndSettle();
    expect(titles.last, 'Nexus | Início');

    await tester.tap(find.text('Mural corporativo'));
    await tester.pumpAndSettle();
    expect(titles.last, 'Nexus | Mural corporativo');
  });
}
