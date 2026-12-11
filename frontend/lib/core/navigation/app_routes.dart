import 'package:flutter/material.dart';

import '../../features/auth/domain/auth_repository.dart';
import '../../features/auth/domain/auth_session.dart';
import '../../features/auth/presentation/forgot_password_screen.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/signup_screen.dart';
import '../../features/culture/domain/culture_repository.dart';
import '../../features/culture/presentation/culture_screen.dart';
import '../../features/career/domain/career_repository.dart';
import '../../features/career/domain/pdi_updater.dart';
import '../../features/career/presentation/career_screen.dart';
import '../../features/hierarchy/domain/hierarchy_repository.dart';
import '../../features/hierarchy/presentation/hierarchy_screen.dart';
import '../../features/home/domain/home_repository.dart';
import '../../features/home/domain/mood_repository.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/news/domain/news_publisher.dart';
import '../../features/news/domain/news_repository.dart';
import '../../features/news/presentation/news_screen.dart';
import '../../features/surveys/domain/feedback_sender.dart';
import '../../features/surveys/domain/mood_recorder.dart';
import '../../features/surveys/domain/surveys_repository.dart';
import '../../features/surveys/presentation/surveys_screen.dart';
import '../../shared/app_shell.dart';
import '../../features/tracks/domain/track_enroller.dart';
import '../../features/tracks/domain/tracks_repository.dart';
import '../../features/tracks/presentation/tracks_screen.dart';
import '../../shared/not_found_page.dart';
import '../../shared/sidebar_controller.dart';
import 'app_destination.dart';
import 'nexus_page_route.dart';
import 'page_title_observer.dart';

/// Definição de uma página: título da aba, se exige login e como montar.
typedef _PageDefinition = ({String title, bool protected, WidgetBuilder builder});

/// Rotas do site em um só lugar. Recebe as dependências (abstratas) já
/// criadas no main.dart e monta cada página com o que ela precisa.
class AppRoutes {
  AppRoutes({
    required this.session,
    required this.authRepository,
    required this.homeRepository,
    required this.moodRepository,
    required this.cultureRepository,
    required this.newsRepository,
    required this.newsPublisher,
    required this.surveysRepository,
    required this.moodRecorder,
    required this.feedbackSender,
    required this.hierarchyRepository,
    required this.tracksRepository,
    required this.trackEnroller,
    required this.careerRepository,
    required this.pdiUpdater,
    required this.sidebarController,
  });

  static const login = '/login';
  static const signup = '/cadastro';
  static const forgotPassword = '/recuperar-senha';
  static final home = AppDestination.home.route;
  static final culture = AppDestination.culture.route;
  static final news = AppDestination.news.route;
  static final surveys = AppDestination.surveys.route;
  static final hierarchy = AppDestination.hierarchy.route;
  static final tracks = AppDestination.tracks.route;
  static final career = AppDestination.career.route;

  final AuthSession session;
  final AuthRepository authRepository;
  final HomeRepository homeRepository;
  final MoodRepository moodRepository;
  final CultureRepository cultureRepository;
  final NewsRepository newsRepository;
  final NewsPublisher newsPublisher;
  final SurveysRepository surveysRepository;
  final MoodRecorder moodRecorder;
  final FeedbackSender feedbackSender;
  final HierarchyRepository hierarchyRepository;
  final TracksRepository tracksRepository;
  final TrackEnroller trackEnroller;
  final CareerRepository careerRepository;
  final PdiUpdater pdiUpdater;

  /// Menu aberto/recolhido, o mesmo em todas as páginas.
  final SidebarController sidebarController;

  /// Mantém o título da aba igual ao da página aberta.
  final NavigatorObserver titleObserver = PageTitleObserver();

  late final Map<String, _PageDefinition> _pages = {
    login: (
      title: 'Entrar',
      protected: false,
      builder: (_) => LoginScreen(repository: authRepository, session: session),
    ),
    signup: (title: 'Cadastro', protected: false, builder: (_) => const SignupScreen()),
    forgotPassword: (
      title: 'Recuperar senha',
      protected: false,
      builder: (_) => ForgotPasswordScreen(repository: authRepository),
    ),
    // Páginas internas: uma por item do menu
    for (final destination in AppDestination.values)
      destination.route: (
        title: destination.label,
        protected: true,
        builder: (_) => _shell(destination),
      ),
  };

  /// Usado pelo MaterialApp para todas as navegações por nome.
  Route<dynamic> onGenerateRoute(RouteSettings settings) {
    final path = _normalize(settings.name);

    // Raiz: manda para o início ou para o login
    if (path == '/') return onGenerateRoute(RouteSettings(name: session.isLoggedIn ? home : login));

    final page = _pages[path];
    if (page == null) return _notFound(settings.name ?? path);

    // Rota protegida sem login: redireciona para o login
    if (page.protected && !session.isLoggedIn) return onGenerateRoute(const RouteSettings(name: login));

    return NexusPageRoute<void>(
      settings: RouteSettings(name: path, arguments: settings.arguments),
      pageTitle: _title(page.title),
      builder: page.builder,
    );
  }

  /// Abre só a página da URL (sem empilhar "/" embaixo), inclusive após F5.
  List<Route<dynamic>> onGenerateInitialRoutes(String initialRoute) =>
      [onGenerateRoute(RouteSettings(name: initialRoute))];

  /// Volta uma página ou, se não houver histórico (entrou pela URL), abre [fallback].
  static void backOr(BuildContext context, String fallback) {
    final navigator = Navigator.of(context);
    if (navigator.canPop()) {
      navigator.pop();
    } else {
      navigator.pushReplacementNamed(fallback);
    }
  }

  // Página interna dentro da casca com menu; o item da rota fica selecionado
  Widget _shell(AppDestination destination) {
    return AppShell(
      current: destination,
      onLogout: session.clear,
      sidebarController: sidebarController,
      builder: (context, size) => switch (destination) {
        AppDestination.home => HomeScreen(
            homeRepository: homeRepository,
            moodRepository: moodRepository,
            screenSize: size,
          ),
        AppDestination.culture => CultureScreen(repository: cultureRepository, screenSize: size),
        AppDestination.news => NewsScreen(
            repository: newsRepository,
            publisher: newsPublisher,
            screenSize: size,
          ),
        AppDestination.surveys => SurveysScreen(
            repository: surveysRepository,
            moodRecorder: moodRecorder,
            feedbackSender: feedbackSender,
            authorName: session.user?.name,
            screenSize: size,
          ),
        AppDestination.hierarchy => HierarchyScreen(repository: hierarchyRepository, screenSize: size),
        AppDestination.tracks => TracksScreen(repository: tracksRepository, enroller: trackEnroller, screenSize: size),
        AppDestination.career => CareerScreen(repository: careerRepository, pdiUpdater: pdiUpdater, screenSize: size),
      },
    );
  }

  // 404: mantém o endereço digitado na barra do navegador
  Route<dynamic> _notFound(String name) {
    return NexusPageRoute<void>(
      settings: RouteSettings(name: name),
      pageTitle: _title('Página não encontrada'),
      builder: (context) => NotFoundPage(
        onGoHome: () => Navigator.pushNamedAndRemoveUntil(context, home, (_) => false),
      ),
    );
  }

  static String _title(String page) => 'Nexus | $page';

  // "/inicio/?x=1" -> "/inicio"
  static String _normalize(String? name) {
    var path = Uri.tryParse(name ?? '/')?.path ?? '/';
    if (path.isEmpty) return '/';
    if (path.length > 1 && path.endsWith('/')) path = path.substring(0, path.length - 1);
    return path;
  }
}
