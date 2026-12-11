import '../mock_database.dart';
import '../mock_handler.dart';
import 'auth_handlers.dart';
import 'career_handler.dart';
import 'culture_handler.dart';
import 'hierarchy_handler.dart';
import 'home_handlers.dart';
import 'news_handler.dart';
import 'surveys_handler.dart';
import 'tracks_handler.dart';

/// Todos os endpoints mockados do Nexus, compartilhando o mesmo banco.
List<MockHandler> nexusHandlers(MockDatabase db) => [
      ...authHandlers(db),
      ...homeHandlers(db),
      ...newsHandlers(db),
      ...surveysHandlers(db),
      ...cultureHandlers(db),
      ...hierarchyHandlers(db),
      ...tracksHandlers(db),
      ...careerHandlers(db),
    ];
