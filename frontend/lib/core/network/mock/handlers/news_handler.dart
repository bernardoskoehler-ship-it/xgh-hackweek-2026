import '../../api_response.dart';
import '../mock_database.dart';
import '../mock_handler.dart';

/// Endpoints do Mural corporativo: GET e POST /news, GET /events e GET /birthdays.
List<MockHandler> newsHandlers(MockDatabase db) => [
      MockRoute('GET', '/news', (_) => ApiResponse.ok({...db.newsPage, 'items': db.news})),
      MockRoute('POST', '/news', (req) {
        final title = req.field('title');
        final message = req.field('message');
        final category = req.field('category');
        if (title.isEmpty || message.isEmpty) {
          return const ApiResponse.error(400, 'Preencha título e mensagem');
        }
        if (!db.publishableCategories.contains(category)) {
          return const ApiResponse.error(400, 'Categoria inválida');
        }
        final item = {
          'id': db.newId('n'),
          'category': category,
          'title': title,
          'summary': message,
          'when': 'Hoje',
          'thumbnail': category == 'eventos' ? 'circle' : 'house',
        };
        // A mais recente vai para o topo do feed
        db.news.insert(0, item);
        return ApiResponse.created(item);
      }),
      MockRoute('GET', '/events', (_) => ApiResponse.ok(db.events)),
      MockRoute('GET', '/birthdays', (_) => ApiResponse.ok(db.birthdays)),
    ];
