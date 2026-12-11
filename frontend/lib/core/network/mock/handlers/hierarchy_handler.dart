import '../../api_response.dart';
import '../mock_database.dart';
import '../mock_handler.dart';

/// GET /hierarchy: textos da página, pessoas (lista plana com managerId) e vagas.
List<MockHandler> hierarchyHandlers(MockDatabase db) => [
      MockRoute('GET', '/hierarchy', (_) {
        return ApiResponse.ok({
          ...db.hierarchyPage,
          'people': db.hierarchyPeople,
          'openPositions': db.openPositions,
        });
      }),
    ];
