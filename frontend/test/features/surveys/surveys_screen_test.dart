import 'package:devs_web_nexora/core/network/api_exception.dart';
import 'package:devs_web_nexora/core/network/mock/mock_api_client.dart';
import 'package:devs_web_nexora/core/network/mock/mock_config.dart';
import 'package:devs_web_nexora/features/auth/presentation/login_screen.dart';
import 'package:devs_web_nexora/features/surveys/data/api_mood_recorder.dart';
import 'package:devs_web_nexora/features/surveys/data/api_surveys_repository.dart';
import 'package:devs_web_nexora/features/surveys/domain/feedback_draft.dart';
import 'package:devs_web_nexora/features/surveys/domain/feedback_sender.dart';
import 'package:devs_web_nexora/features/surveys/domain/surveys_page_data.dart';
import 'package:devs_web_nexora/features/surveys/domain/surveys_repository.dart';
import 'package:devs_web_nexora/features/surveys/presentation/surveys_controller.dart';
import 'package:devs_web_nexora/widgets/list_card.dart';
import 'package:devs_web_nexora/widgets/mood_pill.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_site.dart';

// Repositório que falha (sem rede) na primeira chamada e funciona nas seguintes
class _FailOnceRepository implements SurveysRepository {
  final _api = ApiSurveysRepository(MockApiClient.nexus(config: MockConfig.instant));
  int calls = 0;

  @override
  Future<SurveysPageData> load() async {
    calls++;
    if (calls == 1) throw const NetworkException();
    return _api.load();
  }

  @override
  Future<void> answerSurvey(String id, int score) => _api.answerSurvey(id, score);
}

// Guarda o que seria enviado à API
class _SpySender implements FeedbackSender {
  final drafts = <FeedbackDraft>[];

  @override
  Future<void> send(FeedbackDraft draft) async => drafts.add(draft);
}

Future<void> _open(WidgetTester tester, {Size size = const Size(1440, 1400)}) async {
  await pumpSite(tester, initialRoute: '/pesquisas', loggedIn: true, size: size);
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
}

bool _answerEnabled(WidgetTester tester) =>
    tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'Responder')).onPressed != null;

void main() {
  for (final size in const [Size(1440, 1400), Size(1000, 900), Size(800, 900), Size(390, 844)]) {
    testWidgets('renderiza sem overflow em ${size.width.toInt()}px', (tester) async {
      await _open(tester, size: size);
      expect(tester.takeException(), isNull);
      expect(find.text('Como você está hoje?'), findsOneWidget);
      expect(find.byIcon(Icons.menu).evaluate().isNotEmpty, size.width < 1000);
    });
  }

  testWidgets('mostra o conteúdo da API com "Clima mensal"', (tester) async {
    await _open(tester);
    for (final text in [
      'Pesquisas e feedback', 'Sua voz ajuda a melhorar a empresa',
      'Ótimo', 'Bem', 'Neutro', 'Difícil',
      'Pesquisa de clima', 'Você recomendaria a empresa como lugar para trabalhar?',
      '1 = de jeito nenhum · 5 = com certeza', 'Responder',
      'Sugestões e feedback', 'Assunto', 'Sua mensagem', 'Enviar como anônimo', 'Enviar',
      'Pesquisas abertas', 'Clima mensal', 'Até 12/12', 'Humor semanal', 'Aberta',
      'Humor da semana (RH)', '35%', '40%', '15%', '10%',
      'Minhas sugestões', 'Sala de estudos', 'Horário flexível', 'Respondida', 'Mais mentorias', 'Aprovada',
    ]) {
      expect(find.text(text), findsWidgets, reason: text);
    }
    expect(find.text('Clima trimestral'), findsNothing);
  });

  testWidgets('humor: registra uma vez e depois avisa', (tester) async {
    await _open(tester);
    await _tap(tester, find.text('Bem').first);
    await tester.pumpAndSettle();
    expect(find.text('Humor registrado'), findsOneWidget);
    expect(tester.widget<MoodPill>(find.widgetWithText(MoodPill, 'Bem')).selected, isTrue);

    await _tap(tester, find.widgetWithText(MoodPill, 'Ótimo'));
    await tester.pumpAndSettle();
    expect(find.text('Você já registrou seu humor hoje'), findsOneWidget);
    expect(tester.widget<MoodPill>(find.widgetWithText(MoodPill, 'Bem')).selected, isTrue);
    expect(tester.widget<MoodPill>(find.widgetWithText(MoodPill, 'Ótimo')).selected, isFalse);
  });

  testWidgets('clima: só responde com nota, abre o diálogo e fica "Respondida"', (tester) async {
    await _open(tester);
    expect(_answerEnabled(tester), isFalse);

    await _tap(tester, find.text('4'));
    await tester.pump();
    expect(_answerEnabled(tester), isTrue);

    await _tap(tester, find.text('Responder'));
    await tester.pumpAndSettle();
    expect(find.text('Resposta enviada'), findsOneWidget);
    expect(find.text('Obrigado por participar da pesquisa.'), findsOneWidget);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    expect(_answerEnabled(tester), isFalse);
    // Etiqueta no card + a linha de "Clima mensal" em Pesquisas abertas
    final openSurveys = find.widgetWithText(ListCard, 'Pesquisas abertas');
    expect(find.descendant(of: openSurveys, matching: find.text('Respondida')), findsOneWidget);
    expect(find.text('Até 12/12'), findsNothing);
  });

  testWidgets('sugestão: valida, envia, limpa e aparece no topo "Em análise"', (tester) async {
    await _open(tester);
    await _tap(tester, find.text('Enviar'));
    await tester.pump();
    expect(find.text('Informe o assunto'), findsOneWidget);
    expect(find.text('Escreva sua mensagem'), findsOneWidget);

    await tester.enterText(find.byType(EditableText).at(0), 'Café da tarde');
    await tester.enterText(find.byType(EditableText).at(1), 'curta');
    await _tap(tester, find.text('Enviar'));
    await tester.pump();
    expect(find.text('A mensagem deve ter 10 caracteres ou mais'), findsOneWidget);

    await tester.enterText(find.byType(EditableText).at(1), 'Ter café às 16h no andar');
    await _tap(tester, find.text('Enviar como anônimo'));
    await tester.pump();
    await _tap(tester, find.text('Enviar'));
    await tester.pumpAndSettle();

    expect(find.text('Sugestão enviada'), findsOneWidget);
    final mine = tester.widget<ListCard>(find.widgetWithText(ListCard, 'Minhas sugestões'));
    expect(mine.entries.first, (label: 'Café da tarde', value: 'Em análise'));
    expect(mine.entries, hasLength(4));
    expect(tester.widget<EditableText>(find.byType(EditableText).at(0)).controller.text, isEmpty);
    expect(tester.widget<Checkbox>(find.byType(Checkbox)).value, isFalse);
  });

  testWidgets('pesquisa aberta mostra "Abrindo pesquisa (exemplo)"', (tester) async {
    await _open(tester);
    await _tap(tester, find.text('Humor semanal'));
    await tester.pump();
    expect(find.text('Abrindo pesquisa (exemplo)'), findsOneWidget);
  });

  testWidgets('erro mostra a mensagem amigável e "Tentar de novo" recarrega', (tester) async {
    final repo = _FailOnceRepository();
    await pumpSite(tester, initialRoute: '/pesquisas', loggedIn: true, surveysRepository: repo);
    await tester.pumpAndSettle();
    expect(find.text('Sem conexão. Tente de novo.'), findsOneWidget);

    await tester.tap(find.text('Tentar de novo'));
    await tester.pumpAndSettle();
    expect(find.text('Como você está hoje?'), findsOneWidget);
    expect(repo.calls, 2);
  });

  testWidgets('menu abre /pesquisas selecionado e com o título da aba', (tester) async {
    await pumpSite(tester, initialRoute: '/inicio', loggedIn: true);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pesquisas e feedback'));
    await tester.pumpAndSettle();

    expect(currentRoute(tester), '/pesquisas');
    final item = tester.widget<Semantics>(find
        .ancestor(
          of: find.text('Pesquisas e feedback').first,
          matching: find.byWidgetPredicate((w) => w is Semantics && w.properties.selected != null),
        )
        .first);
    expect(item.properties.selected, isTrue);
  });

  testWidgets('/pesquisas sem login vai para /login', (tester) async {
    await pumpSite(tester, initialRoute: '/pesquisas');
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
  });

  group('controller', () {
    late MockApiClient api;
    late _SpySender sender;
    late SurveysController controller;

    setUp(() {
      api = MockApiClient.nexus(config: MockConfig.instant);
      sender = _SpySender();
      controller = SurveysController(
        repository: ApiSurveysRepository(api),
        moodRecorder: ApiMoodRecorder(api),
        feedbackSender: sender,
        authorName: 'Ana',
      );
    });

    test('anônima não leva o nome; identificada leva', () async {
      await controller.load();
      await controller.sendFeedback(subject: 'A', message: 'Mensagem longa', anonymous: true);
      await controller.sendFeedback(subject: 'B', message: 'Mensagem longa', anonymous: false);

      expect(sender.drafts[0].toJson().containsKey('author'), isFalse);
      expect(sender.drafts[1].toJson()['author'], 'Ana');
    });

    test('humor registrado na Home já vem marcado (uma vez por dia)', () async {
      await api.post('/mood', body: {'mood': 'Neutro'}); // a Home envia o rótulo
      await controller.load();

      expect(controller.selectedMood, MoodOption.neutral);
      expect(await controller.recordMood(MoodOption.great), 'Você já registrou seu humor hoje');
    });
  });
}
