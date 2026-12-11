import 'package:devs_web_nexora/core/network/api_exception.dart';
import 'package:devs_web_nexora/core/network/mock/mock_api_client.dart';
import 'package:devs_web_nexora/core/network/mock/mock_config.dart';
import 'package:devs_web_nexora/features/auth/presentation/login_screen.dart';
import 'package:devs_web_nexora/features/news/data/api_news_publisher.dart';
import 'package:devs_web_nexora/features/news/data/api_news_repository.dart';
import 'package:devs_web_nexora/features/news/domain/news_draft.dart';
import 'package:devs_web_nexora/features/news/domain/news_page_data.dart';
import 'package:devs_web_nexora/features/news/domain/news_repository.dart';
import 'package:devs_web_nexora/features/news/presentation/widgets/news_list_item.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_site.dart';

// Repositório que falha (sem rede) na primeira chamada e funciona nas seguintes
class _FailOnceRepository implements NewsRepository {
  final _api = ApiNewsRepository(MockApiClient.nexus(config: MockConfig.instant));
  int calls = 0;

  @override
  Future<NewsPageData> load() async {
    calls++;
    if (calls == 1) throw const NetworkException();
    return _api.load();
  }
}

Future<void> _open(WidgetTester tester, {Size size = const Size(1440, 1200)}) async {
  await pumpSite(tester, initialRoute: '/noticias', loggedIn: true, size: size);
  await tester.pumpAndSettle();
}

Future<void> _tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
}

void main() {
  for (final size in const [Size(1440, 1200), Size(1000, 900), Size(800, 900), Size(390, 844)]) {
    testWidgets('renderiza sem overflow em ${size.width.toInt()}px', (tester) async {
      await _open(tester, size: size);
      expect(tester.takeException(), isNull);
      expect(find.text('Novo programa de mentoria'), findsOneWidget);
      // Menu fixo a partir de 1000 px; abaixo disso, Drawer
      expect(find.byIcon(Icons.menu).evaluate().isNotEmpty, size.width < 1000);
    });
  }

  testWidgets('mostra o conteúdo da API com as alterações da seção 4', (tester) async {
    await _open(tester);
    for (final text in [
      'Mural corporativo',
      'Destaque', 'Inscrições abertas para mentores e mentorados.', 'Ler notícia',
      'Política de benefícios', 'Confira as novas orientações · Ontem',
      'Boas-vindas aos novos colegas', 'Time Produto entregou no prazo',
      '+ Publicar notícia (RH)',
      'Próximos eventos', '12/12', 'Café com a liderança', 'On-line', 'Confraternização',
      'Aniversariantes da empresa', 'Hoje faz 10 anos', 'Faz 1 ano',
    ]) {
      expect(find.text(text), findsWidgets, reason: text);
    }
    expect(find.text('Notícias internas'), findsNothing);
    expect(find.text('Política de home office atualizada'), findsNothing);
    expect(find.text('Apoio no onboarding'), findsNothing);
  });

  testWidgets('filtros: destaque só em Todas; categoria vazia mostra o aviso', (tester) async {
    await _open(tester);
    await tester.tap(find.text('Reconhecimentos').first);
    await tester.pumpAndSettle();
    expect(find.text('Novo programa de mentoria'), findsNothing);
    expect(find.byType(NewsListItem), findsOneWidget);

    await tester.tap(find.text('Eventos'));
    await tester.pumpAndSettle();
    expect(find.text('Nenhuma notícia nesta categoria'), findsOneWidget);

    await tester.tap(find.text('Todas'));
    await tester.pumpAndSettle();
    expect(find.text('Novo programa de mentoria'), findsOneWidget);
    expect(find.byType(NewsListItem), findsNWidgets(3));
  });

  testWidgets('"Ler notícia" e um item mostram "Abrindo notícia (exemplo)"', (tester) async {
    await _open(tester);
    await _tapVisible(tester, find.text('Ler notícia'));
    await tester.pump();
    expect(find.text('Abrindo notícia (exemplo)'), findsOneWidget);

    await _tapVisible(tester, find.text('Política de benefícios'));
    await tester.pump();
    expect(find.text('Abrindo notícia (exemplo)'), findsOneWidget);
  });

  testWidgets('publicar valida, envia e coloca a notícia no topo do feed', (tester) async {
    await _open(tester);
    // Filtro que esconderia a notícia nova: deve voltar para "Todas"
    await tester.tap(find.text('Reconhecimentos').first);
    await tester.pumpAndSettle();

    await _tapVisible(tester, find.text('+ Publicar notícia (RH)'));
    await tester.pumpAndSettle();
    expect(find.text('Publicar notícia'), findsOneWidget);

    await tester.tap(find.text('Publicar'));
    await tester.pump();
    expect(find.text('Informe o título'), findsOneWidget);
    expect(find.text('Escreva a mensagem'), findsOneWidget);

    await tester.enterText(find.byType(EditableText).at(0), 'Plantão de dúvidas do RH');
    await tester.enterText(find.byType(EditableText).at(1), 'Toda quinta às 15h');
    await tester.tap(find.text('Eventos').last);
    await tester.tap(find.text('Publicar'));
    await tester.pumpAndSettle();

    expect(find.text('Publicar notícia'), findsNothing);
    expect(find.text('Notícia publicada'), findsOneWidget);
    final first = tester.widget<NewsListItem>(find.byType(NewsListItem).first);
    expect(first.title, 'Plantão de dúvidas do RH');
    expect(first.category, 'Eventos');
    expect(find.text('Novo programa de mentoria'), findsOneWidget);
  });

  testWidgets('Enter no título envia o formulário', (tester) async {
    await _open(tester);
    await _tapVisible(tester, find.text('+ Publicar notícia (RH)'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText).at(1), 'Mensagem');
    await tester.enterText(find.byType(EditableText).at(0), 'Título pelo Enter');
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(find.text('Notícia publicada'), findsOneWidget);
  });

  testWidgets('erro mostra a mensagem amigável e "Tentar de novo" recarrega', (tester) async {
    final repo = _FailOnceRepository();
    await pumpSite(tester, initialRoute: '/noticias', loggedIn: true, newsRepository: repo);
    await tester.pumpAndSettle();
    expect(find.text('Sem conexão. Tente de novo.'), findsOneWidget);

    await tester.tap(find.text('Tentar de novo'));
    await tester.pumpAndSettle();
    expect(find.text('Novo programa de mentoria'), findsOneWidget);
    expect(repo.calls, 2);
  });

  testWidgets('menu "Mural corporativo" abre /noticias selecionado', (tester) async {
    await pumpSite(tester, initialRoute: '/inicio', loggedIn: true);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mural corporativo'));
    await tester.pumpAndSettle();

    expect(currentRoute(tester), '/noticias');
    final item = tester.widget<Semantics>(find
        .ancestor(
          of: find.text('Mural corporativo').first,
          matching: find.byWidgetPredicate((w) => w is Semantics && w.properties.selected != null),
        )
        .first);
    expect(item.properties.selected, isTrue);
  });

  testWidgets('/noticias sem login vai para /login', (tester) async {
    await pumpSite(tester, initialRoute: '/noticias');
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
  });

  test('POST /news aparece no topo do GET seguinte', () async {
    final api = MockApiClient.nexus(config: MockConfig.instant);
    final created = await ApiNewsPublisher(api).publish(
      const NewsDraft(title: 'Nova', message: 'Texto', category: NewsCategory.announcements),
    );
    final page = await ApiNewsRepository(api).load();
    expect(page.news.first.id, created.id);
    expect(page.news, hasLength(4));

    final invalid = await api.post('/news', body: {'title': 'X', 'message': 'Y', 'category': 'reconhecimentos'});
    expect(invalid.statusCode, 400);
  });
}
