import '../../api_response.dart';
import '../mock_database.dart';
import '../mock_handler.dart';

/// GET /culture: todos os textos da página Cultura e onboarding.
List<MockHandler> cultureHandlers(MockDatabase db) => [
      MockRoute('GET', '/culture', (_) => ApiResponse.ok(db.culture)),
    ];
