import 'package:devs_web_nexora/core/network/api_exception.dart';
import 'package:devs_web_nexora/core/network/mock/mock_api_client.dart';
import 'package:devs_web_nexora/core/network/mock/mock_config.dart';
import 'package:devs_web_nexora/features/auth/presentation/login_screen.dart';
import 'package:devs_web_nexora/features/tracks/data/api_track_enroller.dart';
import 'package:devs_web_nexora/features/tracks/data/api_tracks_repository.dart';
import 'package:devs_web_nexora/features/tracks/domain/track_enroller.dart';
import 'package:devs_web_nexora/features/tracks/domain/tracks_page_data.dart';
import 'package:devs_web_nexora/features/tracks/domain/tracks_repository.dart';
import 'package:devs_web_nexora/features/tracks/domain/tracks_summary_calculator.dart';
import 'package:devs_web_nexora/features/tracks/presentation/widgets/track_card.dart';
import 'package:devs_web_nexora/features/tracks/presentation/widgets/track_filters.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_site.dart';

// Repositório que falha (sem rede) na primeira chamada e funciona nas seguintes
class _FailOnceRepository implements TracksRepository {
  final _api = ApiTracksRepository(MockApiClient.nexus(config: MockConfig.instant));
  int calls = 0;

  @override
  Future<TracksPageData> load() async {
    calls++;
    if (calls == 1) throw const NetworkException();
    return _api.load();
  }
}

// Inscrição sem rede: toda chamada falha
class _OfflineEnroller implements TrackEnroller {
  @override
  Future<void> start(String trackId) => throw const NetworkException();

  @override
  Future<void> advance(String trackId) => throw const NetworkException();
}

const _desktop = Size(1440, 1600);

Future<void> _open(
  WidgetTester tester, {
  Size size = _desktop,
  TracksRepository? repository,
  TrackEnroller? enroller,
}) async {
  await pumpSite(
    tester,
    initialRoute: '/trilhas',
    loggedIn: true,
    size: size,
    tracksRepository: repository,
    trackEnroller: enroller,
  );
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

// Cartão de uma trilha e o botão dentro dele
Finder _card(String title) => find.ancestor(of: find.text(title), matching: find.byType(TrackCard));
Finder _cardButton(String title, String label) =>
    find.descendant(of: _card(title), matching: find.text(label));

// Pílula de filtro (o texto pode se repetir em outros cartões)
Finder _filter(String label) => find.descendant(of: find.byType(TrackFilters), matching: find.text(label));

void main() {
  for (final size in const [Size(1440, 1600), Size(1000, 1200), Size(800, 1200), Size(390, 844)]) {
    testWidgets('renderiza sem overflow em ${size.width.toInt()}px', (tester) async {
      await _open(tester, size: size);

      expect(tester.takeException(), isNull);
      expect(find.text('Trilhas de capacitação'), findsOneWidget);
      expect(find.text('Onboarding Nexus'), findsWidgets);
    });
  }

  testWidgets('mostra as 5 trilhas, o resumo calculado e a coluna da direita', (tester) async {
    await _open(tester);

    expect(find.byType(TrackCard), findsNWidgets(5));
    expect(find.text('Dados para decisão'), findsNothing);
    expect(find.text('de 5 disponíveis'), findsOneWidget);
    expect(find.text('14 h'), findsOneWidget);
    expect(find.text('neste trimestre'), findsOneWidget);
    expect(find.text('emitido'), findsOneWidget);
    // Faixa "Continue de onde parou"
    expect(find.text('CONTINUE DE ONDE PAROU'), findsOneWidget);
    expect(find.text('Módulo 4 de 5 · Valores no dia a dia · 25 min restantes'), findsOneWidget);
    // Cartão da trilha: módulos, horas e nível
    expect(find.text('6 módulos  ·  4 h 30  ·  Intermediário'), findsOneWidget);
    // Evolução, competências e prazos
    expect(find.text('41%'), findsOneWidget);
    expect(find.text('Meta do ano: 80%'), findsOneWidget);
    expect(find.text('Progresso geral nas trilhas de 2026.'), findsOneWidget);
    expect(find.text('Dados'), findsOneWidget);
    expect(find.text('Quiz de Cultura e valores'), findsOneWidget);
    expect(find.text('DEZ'), findsNWidgets(3));
  });

  testWidgets('botões conforme o progresso', (tester) async {
    await _open(tester);

    expect(_cardButton('Onboarding Nexus', 'Ver certificado'), findsOneWidget);
    expect(_cardButton('Onboarding Nexus', 'Concluída'), findsOneWidget);
    expect(_cardButton('Cultura e valores', 'Continuar'), findsOneWidget);
    expect(_cardButton('Comunicação e feedback', 'Continuar'), findsOneWidget);
    expect(_cardButton('Liderança de times', 'Iniciar'), findsOneWidget);
    expect(_cardButton('Segurança da informação', 'Iniciar'), findsOneWidget);
  });

  testWidgets('filtros e busca sem acentos', (tester) async {
    await _open(tester);

    await _tap(tester, _filter('Em andamento'));
    expect(find.byType(TrackCard), findsNWidgets(2));

    await _tap(tester, _filter('Obrigatórias'));
    expect(find.byType(TrackCard), findsNWidgets(3));

    await _tap(tester, _filter('Carreira'));
    expect(find.byType(TrackCard), findsOneWidget);
    expect(_card('Liderança de times'), findsOneWidget);

    await _tap(tester, _filter('Concluídas'));
    expect(find.byType(TrackCard), findsOneWidget);

    // Busca combina com o filtro: nada concluído fala de "lideranca"
    await tester.enterText(find.byType(TextField), 'lideranca');
    await tester.pumpAndSettle();
    expect(find.text('Nenhuma trilha nesta categoria'), findsOneWidget);

    await _tap(tester, _filter('Todas'));
    expect(find.byType(TrackCard), findsOneWidget);

    // Busca na descrição
    await tester.enterText(find.byType(TextField), 'CLIENTES');
    await tester.pumpAndSettle();
    expect(_card('Segurança da informação'), findsOneWidget);
    expect(find.byType(TrackCard), findsOneWidget);
  });

  testWidgets('Iniciar leva a 5% e vira Continuar; o resumo é recalculado', (tester) async {
    await _open(tester);

    await _tap(tester, _cardButton('Liderança de times', 'Iniciar'));
    expect(_cardButton('Liderança de times', 'Continuar'), findsOneWidget);
    expect(find.descendant(of: _card('Liderança de times'), matching: find.text('5%')), findsOneWidget);
    // Agora são 3 em andamento
    final inProgress = find.ancestor(of: find.text('de 5 disponíveis'), matching: find.byType(Wrap));
    expect(find.descendant(of: inProgress, matching: find.text('3')), findsOneWidget);
  });

  testWidgets('Continuar até 100% abre o diálogo e mostra o certificado', (tester) async {
    await _open(tester);

    // Cultura e valores: 60% → 80%
    await _tap(tester, find.text('Continuar trilha'));
    expect(find.text('Módulo 5 de 5 · Quiz de Cultura e valores · 40 min restantes'), findsOneWidget);
    expect(find.text('Trilha concluída'), findsNothing);

    // 80% → 100%
    await _tap(tester, _cardButton('Cultura e valores', 'Continuar'));
    expect(find.text('Trilha concluída'), findsOneWidget);
    expect(find.text('Parabéns! Seu certificado foi emitido.'), findsOneWidget);
    await _tap(tester, find.text('OK'));

    expect(_cardButton('Cultura e valores', 'Ver certificado'), findsOneWidget);
    expect(find.text('emitidos'), findsOneWidget);
    expect(find.text('Onboarding Nexus, Cultura e valores'), findsOneWidget);
    // A faixa passa para a próxima trilha em andamento
    expect(find.textContaining('Escuta ativa'), findsOneWidget);

    await _tap(tester, _cardButton('Cultura e valores', 'Ver certificado'));
    expect(find.text('Abrindo certificado (exemplo)'), findsOneWidget);
  });

  testWidgets('erro na inscrição vira mensagem amigável', (tester) async {
    await _open(tester, enroller: _OfflineEnroller());

    await _tap(tester, _cardButton('Liderança de times', 'Iniciar'));
    expect(find.text('Sem conexão. Tente de novo.'), findsOneWidget);
    expect(_cardButton('Liderança de times', 'Iniciar'), findsOneWidget);
  });

  testWidgets('erro ao carregar mostra "Tentar de novo"', (tester) async {
    final repository = _FailOnceRepository();
    await _open(tester, repository: repository);

    expect(find.text('Sem conexão. Tente de novo.'), findsOneWidget);
    await _tap(tester, find.text('Tentar de novo'));
    expect(repository.calls, 2);
    expect(find.byType(TrackCard), findsNWidgets(5));
  });

  testWidgets('título da aba e rota protegida', (tester) async {
    final titles = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'SystemChrome.setApplicationSwitcherDescription') {
        titles.add((call.arguments as Map)['label'] as String);
      }
      return null;
    });
    addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));

    await _open(tester);
    expect(titles.last, 'Nexus | Trilhas');
  });

  testWidgets('sem login, /trilhas vai para o login', (tester) async {
    await pumpSite(tester, initialRoute: '/trilhas', loggedIn: false);
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
  });

  group('API mockada e calculadora', () {
    late MockApiClient api;
    setUp(() => api = MockApiClient.nexus(config: MockConfig.instant));

    test('GET /tracks devolve 5 trilhas e o resumo esperado', () async {
      final data = await ApiTracksRepository(api).load();
      final summary = const TracksSummaryCalculator().calculate(data);

      expect(data.tracks, hasLength(5));
      expect(summary.inProgress, 2);
      expect(summary.available, 5);
      expect(summary.completedTitles, ['Onboarding Nexus']);
      expect(summary.studyHours, 14);
      expect(summary.certificates, 1);
      expect(summary.yearProgress, 41);
      expect(summary.continueTrack?.title, 'Cultura e valores');
    });

    test('start e advance aparecem no GET seguinte', () async {
      final enroller = ApiTrackEnroller(api);
      final repository = ApiTracksRepository(api);

      await enroller.start('seguranca');
      var track = (await repository.load()).tracks.firstWhere((t) => t.id == 'seguranca');
      expect(track.progress, 5);

      await enroller.advance('seguranca');
      track = (await repository.load()).tracks.firstWhere((t) => t.id == 'seguranca');
      expect(track.progress, 30);

      // Já iniciada: 400; inexistente: 404
      expect(() => enroller.start('seguranca'), throwsA(isA<ApiException>().having((e) => e.statusCode, 'status', 400)));
      expect(() => enroller.advance('nao-existe'), throwsA(isA<ApiException>().having((e) => e.statusCode, 'status', 404)));
    });

    test('filtros seguem as regras do enum', () async {
      final tracks = (await ApiTracksRepository(api).load()).tracks;
      int count(TrackFilter f) => tracks.where(f.matches).length;

      expect(count(TrackFilter.all), 5);
      expect(count(TrackFilter.inProgress), 2);
      expect(count(TrackFilter.mandatory), 3);
      expect(count(TrackFilter.career), 1);
      expect(count(TrackFilter.completed), 1);
    });
  });
}
