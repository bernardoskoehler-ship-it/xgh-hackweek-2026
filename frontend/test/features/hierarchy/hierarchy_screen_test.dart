import 'package:devs_web_nexora/core/network/api_exception.dart';
import 'package:devs_web_nexora/core/network/mock/mock_api_client.dart';
import 'package:devs_web_nexora/core/network/mock/mock_config.dart';
import 'package:devs_web_nexora/features/auth/presentation/login_screen.dart';
import 'package:devs_web_nexora/features/hierarchy/data/api_hierarchy_repository.dart';
import 'package:devs_web_nexora/features/hierarchy/domain/hierarchy_data.dart';
import 'package:devs_web_nexora/features/hierarchy/domain/hierarchy_repository.dart';
import 'package:devs_web_nexora/features/hierarchy/presentation/widgets/person_node_tile.dart';
import 'package:devs_web_nexora/shared/app_sidebar.dart';
import 'package:devs_web_nexora/shared/not_found_page.dart';
import 'package:devs_web_nexora/shared/sidebar_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_site.dart';

// Repositório que falha (sem rede) na primeira chamada e funciona nas seguintes
class _FailOnceRepository implements HierarchyRepository {
  final _api = ApiHierarchyRepository(MockApiClient.nexus(config: MockConfig.instant));
  int calls = 0;

  @override
  Future<HierarchyData> load() async {
    calls++;
    if (calls == 1) throw const NetworkException();
    return _api.load();
  }
}

const _desktop = Size(1440, 1400);

Future<void> _open(WidgetTester tester, {Size size = _desktop, HierarchyRepository? repository}) async {
  await pumpSite(tester, initialRoute: '/hierarquia', loggedIn: true, size: size, hierarchyRepository: repository);
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

// Cartão da pessoa na árvore
Finder _tile(String name) => find.ancestor(of: find.text(name), matching: find.byType(PersonNodeTile));

// Botão de abrir/fechar os liderados de uma pessoa
Finder _toggleOf(String name) =>
    find.descendant(of: _tile(name), matching: find.byType(InkWell)).last;

Future<void> _search(WidgetTester tester, String text) async {
  await tester.enterText(find.byType(TextField).first, text);
  await tester.pumpAndSettle();
}

void main() {
  for (final size in const [Size(1440, 1400), Size(1000, 900), Size(800, 900), Size(390, 844)]) {
    testWidgets('renderiza sem overflow em ${size.width.toInt()}px', (tester) async {
      await _open(tester, size: size);

      expect(tester.takeException(), isNull);
      expect(find.text('Veja a estrutura da empresa e quem lidera cada time.'), findsOneWidget);
      expect(find.text('Helena Rocha'), findsOneWidget);
    });
  }

  testWidgets('cartões de resumo são calculados a partir dos dados', (tester) async {
    await _open(tester);

    expect(find.text('22'), findsOneWidget);
    expect(find.text('em 4 times'), findsOneWidget);
    expect(find.text('Vagas abertas'), findsOneWidget);
    expect(find.text('em 2 times'), findsOneWidget);
  });

  testWidgets('início: CEO e gerentes abertos; cada nó abre sozinho', (tester) async {
    await _open(tester);

    // Gerentes abertos mostram coordenadores e vagas
    expect(find.text('Patrícia Ramos'), findsOneWidget);
    expect(find.text('Victor Tavares'), findsOneWidget);
    expect(find.text('Designer de UX Júnior'), findsOneWidget);
    // Coordenadores começam fechados
    expect(find.text('Ana Souza'), findsNothing);
    expect(find.text('Larissa Costa'), findsNothing);

    await _tap(tester, _toggleOf('Patrícia Ramos'));
    expect(find.text('Ana Souza'), findsOneWidget);
    expect(find.text('Larissa Costa'), findsNothing);

    await _tap(tester, _toggleOf('Patrícia Ramos'));
    expect(find.text('Ana Souza'), findsNothing);
  });

  testWidgets('Expandir tudo e Recolher tudo', (tester) async {
    await _open(tester);

    await _tap(tester, find.text('Expandir tudo'));
    expect(find.text('Ana Souza'), findsOneWidget);
    expect(find.text('Rafael Nogueira'), findsOneWidget);
    expect(find.text('Isabela Oliveira'), findsOneWidget);

    await _tap(tester, find.text('Recolher tudo'));
    // Ficam só a CEO e os gerentes
    expect(find.text('Helena Rocha'), findsOneWidget);
    expect(find.text('Rita Campos'), findsOneWidget);
    expect(find.text('Patrícia Ramos'), findsNothing);
    expect(find.text('Ana Souza'), findsNothing);
  });

  testWidgets('busca ignora acentos, mostra o caminho e restaura ao limpar', (tester) async {
    await _open(tester);
    await _tap(tester, _toggleOf('Patrícia Ramos'));
    expect(find.text('Ana Souza'), findsOneWidget);

    // "sergio" acha "Sérgio Barros" e mostra seus superiores
    await _search(tester, 'sergio');
    expect(find.text('Helena Rocha'), findsOneWidget);
    expect(find.text('Paula Nunes'), findsOneWidget);
    expect(find.text('Ana Souza'), findsNothing);
    expect(find.text('Carlos Lima'), findsNothing);
    // Nome destacado (Text.rich)
    final highlighted = tester.widget<Text>(find.text('Sérgio Barros'));
    expect(highlighted.textSpan, isNotNull);

    // Busca por e-mail chega a um nível fechado e abre o caminho
    await _search(tester, 'rafael.nogueira');
    expect(find.text('Rafael Nogueira'), findsOneWidget);
    expect(find.text('Camila Duarte'), findsOneWidget);

    await _search(tester, 'xyz');
    expect(find.text('Ninguém encontrado'), findsOneWidget);

    await _search(tester, '');
    expect(find.text('Ana Souza'), findsOneWidget);
    expect(find.text('Rafael Nogueira'), findsNothing);
  });

  testWidgets('selecionar mostra os detalhes no painel e copia o e-mail', (tester) async {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') copied = (call.arguments as Map)['text'] as String;
      return null;
    });
    addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));

    await _open(tester);
    expect(find.text('Selecione uma pessoa para ver os detalhes'), findsOneWidget);

    await _tap(tester, find.text('Victor Tavares'));
    expect(find.text('victor.tavares@nexus.com.br'), findsOneWidget);
    final tile = tester.widget<Semantics>(
      find.descendant(of: _tile('Victor Tavares'), matching: find.byType(Semantics)).first,
    );
    expect(tile.properties.selected, isTrue);

    await _tap(tester, find.byTooltip('Copiar e-mail'));
    expect(copied, 'victor.tavares@nexus.com.br');
    expect(find.text('E-mail copiado'), findsOneWidget);

    await _tap(tester, find.byTooltip('Fechar'));
    expect(find.text('Selecione uma pessoa para ver os detalhes'), findsOneWidget);
  });

  testWidgets('no celular os detalhes abrem em bottom sheet', (tester) async {
    await _open(tester, size: const Size(390, 844));
    expect(find.text('Selecione uma pessoa para ver os detalhes'), findsNothing);

    await _tap(tester, find.text('Helena Rocha'));
    expect(find.byType(BottomSheet), findsOneWidget);
    expect(find.text('helena.rocha@nexus.com.br'), findsOneWidget);

    await _tap(tester, find.byTooltip('Fechar'));
    expect(find.byType(BottomSheet), findsNothing);
  });

  testWidgets('aba Lista: ordem por nível, vagas no fim e busca', (tester) async {
    await _open(tester);

    await _tap(tester, find.text('Lista'));
    expect(find.text('Expandir tudo'), findsNothing);
    // Todas as pessoas aparecem, inclusive as de níveis fechados na árvore
    expect(find.text('Ana Souza'), findsOneWidget);
    expect(find.text('isabela.oliveira@nexus.com.br'), findsOneWidget);
    final helena = tester.getTopLeft(find.text('Helena Rocha')).dy;
    final carlos = tester.getTopLeft(find.text('Carlos Lima')).dy;
    final ana = tester.getTopLeft(find.text('Ana Souza')).dy;
    final vaga = tester.getTopLeft(find.text('Analista de QA Júnior')).dy;
    expect(helena < carlos && carlos < ana && ana < vaga, isTrue);

    await _search(tester, 'qa');
    expect(find.text('Camila Duarte'), findsOneWidget);
    expect(find.text('Ana Souza'), findsNothing);
  });

  testWidgets('vaga aberta, Exportar PDF e Editar estrutura mostram aviso', (tester) async {
    await _open(tester);

    await _tap(tester, find.text('Designer de UX Júnior'));
    expect(find.text('Vaga aberta (exemplo)'), findsOneWidget);

    await _tap(tester, find.text('Exportar PDF'));
    expect(find.text('Exportação em breve (exemplo)'), findsOneWidget);

    await _tap(tester, find.text('Editar estrutura'));
    expect(find.text('Edição em breve (exemplo)'), findsOneWidget);
  });

  testWidgets('erro mostra "Tentar de novo" e recarrega', (tester) async {
    final repository = _FailOnceRepository();
    await _open(tester, repository: repository);

    expect(find.text('Sem conexão. Tente de novo.'), findsOneWidget);
    await _tap(tester, find.text('Tentar de novo'));
    expect(repository.calls, 2);
    expect(find.text('Helena Rocha'), findsOneWidget);
  });

  testWidgets('rota protegida, título da aba e item do menu', (tester) async {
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
    await tester.tap(find.descendant(of: find.byType(AppSidebar), matching: find.text('Hierarquia')));
    await tester.pumpAndSettle();
    expect(currentRoute(tester), '/hierarquia');
    expect(titles.last, 'Nexus | Hierarquia');
  });

  testWidgets('sem login, /hierarquia vai para o login', (tester) async {
    await pumpSite(tester, initialRoute: '/hierarquia', loggedIn: false);
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
  });

  testWidgets('Colaboradores e Organograma saíram do menu e das rotas', (tester) async {
    await pumpSite(tester, initialRoute: '/inicio', loggedIn: true, size: _desktop);
    await tester.pumpAndSettle();

    final sidebar = find.byType(AppSidebar);
    expect(find.descendant(of: sidebar, matching: find.text('Colaboradores')), findsNothing);
    expect(find.descendant(of: sidebar, matching: find.text('Organograma')), findsNothing);
    expect(find.descendant(of: sidebar, matching: find.byIcon(Icons.logout)), findsOneWidget);

    for (final route in ['/colaboradores', '/organograma']) {
      tester.state<NavigatorState>(find.byType(Navigator).first).pushNamed(route);
      await tester.pumpAndSettle();
      expect(find.byType(NotFoundPage), findsOneWidget);
    }
  });

  testWidgets('menu recolhido continua recolhido ao trocar de página', (tester) async {
    final controller = DefaultSidebarController();
    await pumpSite(tester, initialRoute: '/inicio', loggedIn: true, size: _desktop, sidebarController: controller);
    await tester.pumpAndSettle();

    await _tap(tester, find.bySemanticsLabel('Recolher menu'));
    expect(controller.isCollapsed, isTrue);
    expect(tester.getSize(find.byType(AppSidebar)).width, 72);
    // Só ícones: os nomes viram Tooltip
    expect(find.descendant(of: find.byType(AppSidebar), matching: find.text('Trilhas')), findsNothing);

    await _tap(tester, find.byTooltip('Hierarquia'));
    expect(currentRoute(tester), '/hierarquia');
    expect(tester.getSize(find.byType(AppSidebar)).width, 72);

    await _tap(tester, find.bySemanticsLabel('Abrir menu'));
    expect(tester.getSize(find.byType(AppSidebar)).width, 230);
    expect(find.descendant(of: find.byType(AppSidebar), matching: find.text('Trilhas')), findsOneWidget);
  });

  testWidgets('abaixo de 1000px o menu fica no Drawer, sempre aberto', (tester) async {
    final controller = DefaultSidebarController(collapsed: true);
    await pumpSite(tester, initialRoute: '/hierarquia', loggedIn: true, size: const Size(800, 900), sidebarController: controller);
    await tester.pumpAndSettle();

    expect(find.byType(AppSidebar), findsNothing);
    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
    expect(find.descendant(of: find.byType(AppSidebar), matching: find.text('Trilhas')), findsOneWidget);
    expect(find.bySemanticsLabel('Abrir menu'), findsNothing);
  });
}
