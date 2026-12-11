import 'package:flutter/material.dart';
import 'package:flutter_web_plugins/url_strategy.dart';

import 'core/navigation/app_routes.dart';
import 'core/network/api_client.dart';
import 'core/network/mock/mock_api_client.dart';
import 'features/auth/data/api_auth_repository.dart';
import 'features/auth/data/platform_session_store.dart';
import 'features/auth/domain/auth_session.dart';
import 'features/culture/data/api_culture_repository.dart';
import 'features/career/data/api_career_repository.dart';
import 'features/career/data/api_pdi_updater.dart';
import 'features/hierarchy/data/api_hierarchy_repository.dart';
import 'features/home/data/api_home_repository.dart';
import 'features/home/data/api_mood_repository.dart';
import 'features/news/data/api_news_publisher.dart';
import 'features/news/data/api_news_repository.dart';
import 'features/surveys/data/api_feedback_sender.dart';
import 'features/surveys/data/api_mood_recorder.dart';
import 'features/surveys/data/api_surveys_repository.dart';
import 'features/tracks/data/api_track_enroller.dart';
import 'features/tracks/data/api_tracks_repository.dart';
import 'nexus_site.dart';
import 'shared/sidebar_controller.dart';

/// Único lugar onde as implementações concretas são criadas.
void main() {
  // URLs sem "#": /inicio em vez de /#/inicio
  usePathUrlStrategy();

  // Para usar a API real, troque só esta linha
  final ApiClient apiClient = MockApiClient.nexus();

  final session = AuthSession(createPlatformSessionStore());

  runApp(
    NexusSite(
      routes: AppRoutes(
        session: session,
        authRepository: ApiAuthRepository(apiClient),
        homeRepository: ApiHomeRepository(apiClient),
        moodRepository: ApiMoodRepository(apiClient),
        cultureRepository: ApiCultureRepository(apiClient),
        newsRepository: ApiNewsRepository(apiClient),
        newsPublisher: ApiNewsPublisher(apiClient),
        surveysRepository: ApiSurveysRepository(apiClient),
        moodRecorder: ApiMoodRecorder(apiClient),
        feedbackSender: ApiFeedbackSender(apiClient),
        hierarchyRepository: ApiHierarchyRepository(apiClient),
        tracksRepository: ApiTracksRepository(apiClient),
        trackEnroller: ApiTrackEnroller(apiClient),
        careerRepository: ApiCareerRepository(apiClient),
        pdiUpdater: ApiPdiUpdater(apiClient),
        // Criado uma vez: o menu aberto/recolhido vale para todas as páginas
        sidebarController: DefaultSidebarController(),
      ),
    ),
  );
}
