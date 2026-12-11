import 'package:devs_web_nexora/core/network/api_exception.dart';
import 'package:devs_web_nexora/core/network/mock/mock_api_client.dart';
import 'package:devs_web_nexora/core/network/mock/mock_config.dart';
import 'package:devs_web_nexora/features/auth/presentation/login_screen.dart';
import 'package:devs_web_nexora/features/career/data/api_career_repository.dart';
import 'package:devs_web_nexora/features/career/data/api_pdi_updater.dart';
import 'package:devs_web_nexora/features/career/domain/career_page_data.dart';
import 'package:devs_web_nexora/features/career/domain/career_repository.dart';
import 'package:devs_web_nexora/features/career/domain/pdi_updater.dart';
import 'package:devs_web_nexora/features/career/presentation/widgets/pdi_card.dart';
import 'package:devs_web_nexora/features/hierarchy/data/api_hierarchy_repository.dart';
import 'package:devs_web_nexora/features/tracks/presentation/widgets/track_card.dart';
import 'package:devs_web_nexora/shared/app_sidebar.dart';
import 'package:devs_web_nexora/shared/not_found_page.dart';
import 'package:devs_web_nexora/widgets/compact_person_card.dart';
import 'package:devs_web_nexora/widgets/timeline.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_site.dart';

// Repositório que falha (sem rede) na primeira chamada e funciona nas seguintes
class _FailOnceRepository implements CareerRepository {
  final _api = ApiCareerRepository(MockApiClient.nexus(config: MockConfig.instant));
  int calls = 0;

  @override
  Future<CareerPageData> load() async {
    calls++;
    if (calls == 1) throw const NetworkException();
    return _api.load();
  }
}

// Atualização sem rede: sempre falha
class _OfflineUpdater implements PdiUpdater {
  @override
  Future<PdiGoal> updateStatus(String goalId, PdiStatus status) => throw const NetworkException();
}

const _desktop = Size(1440, 1800);

Future<void> _open(WidgetTester tester, {Size size = _desktop, CareerRepository? repository, PdiUpdater? updater}) async {
  await pumpSite(
    tester,
    initialRoute: '/pdi',
    loggedIn: true,
    size: size,
    careerRepository: repository,
    pdiUpdater: updater,
  );
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

// Etiqueta de status de uma meta do PDI
Finder _goalTag(String goal, String status) => find.descendant(
      of: find.ancestor(of: find.text(goal), matching: find.byType(InkWell)).first,
      matching: find.text(status),
    );

void main() {
  for (final size in const [Size(1440, 1800), Size(1000, 1400), Size(800, 1400), Size(390, 844)]) {
    testWidgets('renderiza sem overflow em ${size.width.toInt()}px', (tester) async {
      await _open(tester, size: size);

      expect(tester.takeException(), isNull);
      expect(find.text('Ana Souza'), findsWidgets);
      expect(find.byType(Timeline), findsOneWidget);
    });
  }

  testWidgets('perfil, caminho de carreira e metas do próximo nível', (tester) async {
    await _open(tester);

    expect(find.text('Ativa'), findsOneWidget);
    expect(find.text('Analista de Produto · Time de Produto'), findsOneWidget);
    expect(find.text('ana.souza@nexus.com.br'), findsOneWidget);
    expect(find.text('Gestor'), findsOneWidget);
    expect(find.text('Patrícia Ramos'), findsWidgets);
    expect(find.text('set/2023'), findsOneWidget);
    expect(find.text('Analista Pleno'), findsOneWidget);

    expect(find.text('Trilha de carreira: Produto'), findsOneWidget);
    for (final label in ['Concluído', 'Você está aqui', 'Próximo passo', 'Futuro']) {
      expect(find.text(label), findsOneWidget);
    }
    expect(find.text('Para chegar a Analista Sênior'), findsOneWidget);
    expect(find.text('Mentoria com Carlos Lima (6 encontros)'), findsOneWidget);
    expect(find.text('66%'), findsOneWidget);
  });

  testWidgets('posição na organização vem da Hierarquia', (tester) async {
    await _open(tester);

    final cards = find.byType(CompactPersonCard);
    expect(cards, findsNWidgets(6));
    final names = [for (final c in tester.widgetList<CompactPersonCard>(cards)) c.name];
    expect(names, ['Helena Rocha', 'Carlos Lima', 'Patrícia Ramos', 'Ana Souza', 'Fernanda Gomes', 'Tiago Martins']);

    final ana = tester.widgetList<CompactPersonCard>(cards).firstWhere((c) => c.name == 'Ana Souza');
    expect(ana.highlighted, isTrue);
    expect(ana.role, 'Você · Analista de Produto Pleno');
    expect(find.text('Você reporta a Patrícia Ramos e trabalha com mais 2 pessoas do time de Produto.'), findsOneWidget);

    // Mesmos dados do GET /hierarchy
    final hierarchy = await tester.runAsync(
      () => ApiHierarchyRepository(MockApiClient.nexus(config: MockConfig.instant)).load(),
    );
    final patricia = hierarchy!.people.firstWhere((p) => p.name == 'Patrícia Ramos');
    expect(tester.widgetList<CompactPersonCard>(cards).firstWhere((c) => c.name == 'Patrícia Ramos').role, patricia.role);

    await _tap(tester, find.widgetWithText(CompactPersonCard, 'Tiago Martins'));
    expect(find.text('Tiago Martins · Analista de Produto Júnior'), findsOneWidget);
  });

  testWidgets('coluna da direita', (tester) async {
    await _open(tester);

    expect(find.text('Cultura e valores'), findsOneWidget);
    expect(find.text('Comunicação e feedback'), findsOneWidget);
    expect(find.text('Gestão de projetos'), findsOneWidget);
    expect(find.text('Análise de dados'), findsOneWidget);
    expect(find.text('Parceria muito boa nas entregas de design.'), findsOneWidget);
    expect(find.text('Concluído em out/2023'), findsOneWidget);
  });

  testWidgets('Editar perfil, etapa e "Ver todas as trilhas"', (tester) async {
    await _open(tester);

    await _tap(tester, find.text('Editar perfil'));
    expect(find.text('Edição em breve (exemplo)'), findsOneWidget);

    await _tap(tester, find.text('Analista Sênior'));
    expect(find.byType(BottomSheet), findsOneWidget);
    expect(find.descendant(of: find.byType(BottomSheet), matching: find.text('previsão 2026')), findsOneWidget);
    expect(find.descendant(of: find.byType(BottomSheet), matching: find.text('Próximo passo')), findsOneWidget);
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();

    await _tap(tester, find.text('Ver todas as trilhas →'));
    expect(currentRoute(tester), '/trilhas');
    expect(find.byType(TrackCard), findsNWidgets(5));
  });

  testWidgets('alterar o status de uma meta do PDI', (tester) async {
    await _open(tester);
    const goal = 'Aprender análise de dados com SQL';
    expect(_goalTag(goal, 'Não iniciada'), findsOneWidget);
    expect(find.text('Prazo: jun/2026 · trilha Dados para decisão'), findsOneWidget);

    await _tap(tester, find.descendant(of: find.byType(PdiCard), matching: find.text(goal)));
    final sheet = find.byType(BottomSheet);
    expect(find.descendant(of: sheet, matching: find.text('Prazo: jun/2026')), findsOneWidget);

    await _tap(tester, find.descendant(of: sheet, matching: find.text('Em andamento')));
    await _tap(tester, find.text('Salvar'));
    expect(find.byType(BottomSheet), findsNothing);
    expect(find.text('PDI atualizado'), findsOneWidget);
    expect(_goalTag(goal, 'Em andamento'), findsOneWidget);
  });

  testWidgets('erro ao salvar mostra a mensagem no sheet', (tester) async {
    await _open(tester, updater: _OfflineUpdater());

    await _tap(tester, find.descendant(of: find.byType(PdiCard), matching: find.text('Aprender análise de dados com SQL')));
    await _tap(tester, find.descendant(of: find.byType(BottomSheet), matching: find.text('Concluída')));
    await _tap(tester, find.text('Salvar'));
    expect(find.byType(BottomSheet), findsOneWidget);
    expect(find.text('Sem conexão. Tente de novo.'), findsOneWidget);
  });

  testWidgets('no celular a linha do tempo fica vertical', (tester) async {
    await _open(tester, size: const Size(390, 844));
    expect(tester.widget<Timeline>(find.byType(Timeline)).vertical, isTrue);
  });

  testWidgets('erro ao carregar mostra "Tentar de novo"', (tester) async {
    final repository = _FailOnceRepository();
    await _open(tester, repository: repository);

    expect(find.text('Sem conexão. Tente de novo.'), findsOneWidget);
    await _tap(tester, find.text('Tentar de novo'));
    expect(repository.calls, 2);
    expect(find.text('ana.souza@nexus.com.br'), findsOneWidget);
  });

  testWidgets('menu: "PDI" no lugar de "Minha carreira", título e rota antiga', (tester) async {
    final titles = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'SystemChrome.setApplicationSwitcherDescription') {
        titles.add((call.arguments as Map)['label'] as String);
      }
      return null;
    });
    addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));

    await pumpSite(tester, initialRoute: '/inicio', loggedIn: true, size: _desktop);
    await tester.pumpAndSettle();
    final sidebar = find.byType(AppSidebar);
    expect(find.descendant(of: sidebar, matching: find.text('Minha carreira')), findsNothing);

    await tester.tap(find.descendant(of: sidebar, matching: find.text('PDI')));
    await tester.pumpAndSettle();
    expect(currentRoute(tester), '/pdi');
    expect(titles.last, 'Nexus | PDI');
    final item = tester.widget<Semantics>(find
        .ancestor(
          of: find.descendant(of: sidebar, matching: find.text('PDI')),
          matching: find.byWidgetPredicate((w) => w is Semantics && w.properties.selected != null),
        )
        .first);
    expect(item.properties.selected, isTrue);
    expect(find.descendant(of: sidebar, matching: find.byIcon(Icons.person_outline)), findsOneWidget);

    tester.state<NavigatorState>(find.byType(Navigator).first).pushNamed('/carreira');
    await tester.pumpAndSettle();
    expect(find.byType(NotFoundPage), findsOneWidget);
  });

  testWidgets('sem login, /pdi vai para o login', (tester) async {
    await pumpSite(tester, initialRoute: '/pdi', loggedIn: false);
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
  });

  group('API mockada', () {
    late MockApiClient api;
    setUp(() => api = MockApiClient.nexus(config: MockConfig.instant));

    test('PUT /career/pdi/{id} persiste no GET seguinte', () async {
      final goal = await ApiPdiUpdater(api).updateStatus('sql', PdiStatus.done);
      expect(goal.status, PdiStatus.done);

      final data = await ApiCareerRepository(api).load();
      expect(data.pdi.firstWhere((g) => g.id == 'sql').status, PdiStatus.done);
      expect(data.profile.manager, 'Patrícia Ramos');
      expect(data.org.chain.map((p) => p.name), ['Helena Rocha', 'Carlos Lima', 'Patrícia Ramos']);
      expect(data.tracks.map((t) => t.value), [60, 25]);
    });

    test('status inválido dá 400 e meta inexistente dá 404', () async {
      expect((await api.put('/career/pdi/sql', body: {'status': 'xyz'})).statusCode, 400);
      expect((await api.put('/career/pdi/nada', body: {'status': 'concluida'})).statusCode, 404);
    });
  });
}
