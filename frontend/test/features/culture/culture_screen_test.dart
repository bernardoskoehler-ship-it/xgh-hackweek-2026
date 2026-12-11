import 'package:devs_web_nexora/core/network/api_exception.dart';
import 'package:devs_web_nexora/core/network/mock/mock_api_client.dart';
import 'package:devs_web_nexora/core/network/mock/mock_config.dart';
import 'package:devs_web_nexora/features/auth/presentation/login_screen.dart';
import 'package:devs_web_nexora/features/culture/data/api_culture_repository.dart';
import 'package:devs_web_nexora/features/culture/domain/culture_data.dart';
import 'package:devs_web_nexora/features/culture/domain/culture_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_site.dart';

// Repositório que falha (sem rede) na primeira chamada e funciona nas seguintes
class _FailOnceRepository implements CultureRepository {
  final _api = ApiCultureRepository(MockApiClient.nexus(config: MockConfig.instant));
  int calls = 0;

  @override
  Future<CultureData> load() async {
    calls++;
    if (calls == 1) throw const NetworkException();
    return _api.load();
  }
}

Future<void> _open(WidgetTester tester, {Size size = const Size(1440, 1000)}) async {
  await pumpSite(tester, initialRoute: '/cultura', loggedIn: true, size: size);
  await tester.pumpAndSettle();
}

void main() {
  for (final size in const [Size(1440, 1100), Size(1000, 900), Size(800, 900), Size(390, 844)]) {
    testWidgets('renderiza sem overflow em ${size.width.toInt()}px', (tester) async {
      await _open(tester, size: size);
      expect(tester.takeException(), isNull);
      expect(find.text('Nossos valores'), findsOneWidget);
      // Menu fixo a partir de 1000 px; abaixo disso, Drawer
      expect(find.byIcon(Icons.menu).evaluate().isNotEmpty, size.width < 1000);
    });
  }

  testWidgets('mostra o conteúdo da API com as alterações de Políticas e Missão', (tester) async {
    await _open(tester);
    for (final text in [
      'Cultura e onboarding',
      'Valores, políticas, guias e materiais de apoio',
      'Colaboração', 'Transparência', 'Aprendizado', 'Respeito',
      'Agir com ética e transparência',
      'Política de governança e de compliance',
      'Conscientização e combate ao assédio',
      '1. Conheça a empresa', '3. Fale com seu padrinho',
      'Manual do colaborador', 'Dia 90', 'Benefícios e férias',
      'Próximo: ler o código de conduta', '60%',
    ]) {
      expect(find.text(text), findsWidgets, reason: text);
    }
    expect(find.text('Home office'), findsNothing);
    expect(find.text('Férias'), findsNothing);
    expect(find.text('PDF'), findsNWidgets(3));
  });

  testWidgets('política e material mostram "Abrindo documento (exemplo)"', (tester) async {
    await _open(tester);
    await tester.tap(find.text('Código de conduta'));
    await tester.pump();
    expect(find.text('Abrindo documento (exemplo)'), findsOneWidget);

    await tester.tap(find.text('Perguntas frequentes'));
    await tester.pump();
    expect(find.text('Abrindo documento (exemplo)'), findsOneWidget);
  });

  testWidgets('tocar num passo alterna Feito/Pendente e recalcula o progresso', (tester) async {
    await _open(tester);
    expect(find.text('Pendente'), findsOneWidget);

    await tester.tap(find.text('3. Fale com seu padrinho'));
    await tester.pump();
    expect(find.text('Pendente'), findsNothing);
    expect(find.text('100%'), findsOneWidget);

    await tester.tap(find.text('1. Conheça a empresa'));
    await tester.pump();
    expect(find.text('Pendente'), findsOneWidget);
    expect(find.text('67%'), findsOneWidget);
  });

  testWidgets('"Continuar" mostra o próximo passo', (tester) async {
    await _open(tester);
    await tester.ensureVisible(find.text('Continuar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continuar'));
    await tester.pump();
    expect(find.text('Próximo passo: ler o código de conduta'), findsOneWidget);
  });

  testWidgets('erro mostra "Tentar de novo" e recarrega', (tester) async {
    final repo = _FailOnceRepository();
    await pumpSite(tester, initialRoute: '/cultura', loggedIn: true, cultureRepository: repo);
    await tester.pumpAndSettle();
    expect(find.text('Sem conexão. Tente de novo.'), findsOneWidget);

    await tester.tap(find.text('Tentar de novo'));
    await tester.pumpAndSettle();
    expect(find.text('Nossos valores'), findsOneWidget);
    expect(repo.calls, 2);
  });

  testWidgets('menu abre /cultura com o item selecionado', (tester) async {
    await pumpSite(tester, initialRoute: '/inicio', loggedIn: true);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cultura e onboarding'));
    await tester.pumpAndSettle();

    expect(currentRoute(tester), '/cultura');
    final item = tester.widget<Semantics>(find
        .ancestor(
          of: find.text('Cultura e onboarding').first,
          matching: find.byWidgetPredicate((w) => w is Semantics && w.properties.selected != null),
        )
        .first);
    expect(item.properties.selected, isTrue);
  });

  testWidgets('/cultura sem login vai para /login', (tester) async {
    await pumpSite(tester, initialRoute: '/cultura');
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
  });

  test('GET /culture vira CultureData', () async {
    final data = await ApiCultureRepository(MockApiClient.nexus(config: MockConfig.instant)).load();
    expect(data.missionVision.items.map((i) => i.label), ['Missão', 'Visão', 'Valores']);
    expect(data.guide.steps.where((s) => s.done), hasLength(2));
    expect(data.progress.value, 0.6);
  });
}
