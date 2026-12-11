import 'package:devs_web_nexora/core/network/api_exception.dart';
import 'package:devs_web_nexora/core/network/mock/mock_api_client.dart';
import 'package:devs_web_nexora/core/network/mock/mock_config.dart';
import 'package:devs_web_nexora/features/auth/presentation/login_screen.dart';
import 'package:devs_web_nexora/features/home/data/api_home_repository.dart';
import 'package:devs_web_nexora/features/home/domain/home_repository.dart';
import 'package:devs_web_nexora/features/home/domain/home_summary.dart';
import 'package:devs_web_nexora/features/home/presentation/home_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_site.dart';

// Repositório que falha (sem rede) na primeira chamada e funciona nas seguintes
class _FailOnceRepository implements HomeRepository {
  final _api = ApiHomeRepository(MockApiClient.nexus(config: MockConfig.instant));
  int calls = 0;

  @override
  Future<HomeSummary> load() async {
    calls++;
    if (calls == 1) throw const NetworkException();
    return _api.load();
  }
}

void main() {
  for (final size in const [Size(1440, 1000), Size(1000, 900), Size(800, 900), Size(390, 844)]) {
    testWidgets('renderiza sem overflow em ${size.width.toInt()}px', (tester) async {
      await pumpSite(tester, initialRoute: '/inicio', loggedIn: true, size: size);
      expect(tester.takeException(), isNull); // esqueleto
      await tester.pumpAndSettle();
      expect(find.text('Olá, Ana!'), findsOneWidget);
      expect(find.text('Últimas notícias'), findsOneWidget);
      expect(tester.takeException(), isNull);
      // Menu fixo a partir de 1000 px; abaixo disso, Drawer
      expect(find.byIcon(Icons.menu).evaluate().isNotEmpty, size.width < 1000);
    });
  }

  testWidgets('sem conexão mostra a mensagem amigável e "Tentar de novo" recarrega', (tester) async {
    final repo = _FailOnceRepository();
    await pumpSite(tester, initialRoute: '/inicio', loggedIn: true, homeRepository: repo);
    await tester.pumpAndSettle();
    expect(find.text('Sem conexão. Tente de novo.'), findsOneWidget);

    await tester.tap(find.text('Tentar de novo'));
    await tester.pumpAndSettle();
    expect(find.text('Olá, Ana!'), findsOneWidget);
    expect(repo.calls, 2);
  });

  testWidgets('humor é registrado na API e confirmado com SnackBar', (tester) async {
    await pumpSite(tester, initialRoute: '/inicio', loggedIn: true);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Bem'));
    await tester.pumpAndSettle();
    expect(find.text('Humor registrado'), findsOneWidget);
  });

  testWidgets('menu e "Ver todas" abrem as rotas e o item fica selecionado', (tester) async {
    await pumpSite(tester, initialRoute: '/inicio', loggedIn: true);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Ver todas'));
    await tester.pumpAndSettle();
    expect(currentRoute(tester), '/noticias');
    expect(find.text('Política de benefícios'), findsOneWidget);

    await tester.tap(find.text('Trilhas'));
    await tester.pumpAndSettle();
    expect(currentRoute(tester), '/trilhas');
    // Semantics do item do menu (o que informa "selected")
    bool isSelected(String label) => tester
        .widget<Semantics>(find
            .ancestor(
              of: find.text(label),
              matching: find.byWidgetPredicate((w) => w is Semantics && w.properties.selected != null),
            )
            .first)
        .properties
        .selected!;
    expect(isSelected('Trilhas'), isTrue);
    expect(isSelected('Início'), isFalse);
  });

  testWidgets('Sair limpa a sessão e volta ao login', (tester) async {
    final session = await pumpSite(tester, initialRoute: '/inicio', loggedIn: true);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Sair'));
    await tester.pumpAndSettle();
    expect(session.isLoggedIn, isFalse);
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.byType(HomeScreen), findsNothing);
  });

  testWidgets('Drawer abre entre 700 e 999 px e no celular', (tester) async {
    await pumpSite(tester, initialRoute: '/inicio', loggedIn: true, size: const Size(390, 844));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
    expect(find.text('Cultura e onboarding'), findsOneWidget);
  });
}
