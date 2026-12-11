import '../../api_response.dart';
import '../mock_database.dart';
import '../mock_handler.dart';

/// Endpoints de Pesquisas e feedback: GET /surveys, POST /surveys/{id}/answer,
/// POST /mood, GET e POST /suggestions.
List<MockHandler> surveysHandlers(MockDatabase db) => [
      MockRoute('GET', '/surveys', (_) => ApiResponse.ok(_page(db))),
      MockRoute('POST', '/surveys/{id}/answer', (req) {
        final survey = MockDatabase.findById(db.surveys, req.params['id']!);
        if (survey == null) return const ApiResponse.error(404, 'Pesquisa não encontrada');
        final score = req.body?['score'];
        final scale = (survey['scale'] as int?) ?? 5;
        if (score is! int || score < 1 || score > scale) {
          return ApiResponse.error(400, 'Escolha uma nota de 1 a $scale');
        }
        survey['score'] = score;
        db.surveyAnswers.add({'surveyId': survey['id'], 'score': score});
        return const ApiResponse.ok({'answered': true});
      }),
      MockRoute('POST', '/mood', (req) {
        // Aceita o id (Pesquisas) ou o rótulo (Home)
        final value = req.field('mood');
        final id = db.moods.containsKey(value)
            ? value
            : db.moods.entries.where((e) => e.value == value).map((e) => e.key).firstOrNull;
        if (id == null) return const ApiResponse.error(400, 'Humor inválido');
        final entry = {'mood': id, 'at': DateTime.now().toIso8601String()};
        db.moodLog.add(entry);
        return ApiResponse.created(entry, message: 'Humor registrado');
      }),
      MockRoute('GET', '/suggestions', (_) {
        return ApiResponse.ok({
          'title': db.suggestionsPage['title'],
          'items': [
            for (final s in db.suggestions) {'id': s['id'], 'subject': s['subject'], 'status': s['status']},
          ],
        });
      }),
      MockRoute('POST', '/suggestions', (req) {
        final subject = req.field('subject');
        final message = req.field('message');
        if (subject.isEmpty || message.length < 10) {
          return const ApiResponse.error(400, 'Preencha o assunto e uma mensagem com 10 caracteres ou mais');
        }
        final item = {
          'id': db.newId('sg'),
          'subject': subject,
          'message': message,
          // Anônima: o corpo não traz autor
          'author': req.body?['author'],
          'status': db.suggestionsPage['newStatus'],
        };
        db.suggestions.insert(0, item);
        return ApiResponse.created(item);
      }),
    ];

// Página de pesquisas: textos, card de clima, lista aberta e humor de hoje
Map<String, dynamic> _page(MockDatabase db) {
  final climate = MockDatabase.findById(db.surveys, db.climateSurveyId)!;
  final answered = climate['score'] != null;
  return {
    ...db.surveysPage,
    'climate': {
      'id': climate['id'],
      'title': climate['cardTitle'],
      'question': climate['question'],
      'legend': climate['legend'],
      'scale': climate['scale'],
      'answerLabel': climate['answerLabel'],
      'answeredLabel': climate['answeredLabel'],
      'score': climate['score'],
    },
    'openSurveys': [
      for (final s in db.surveys)
        {
          'id': s['id'],
          'title': s['title'],
          // Depois de respondida, a linha mostra "Respondida"
          'status': s['id'] == climate['id'] && answered ? climate['answeredLabel'] : s['status'],
        },
    ],
    'moodToday': db.moodLog.isEmpty ? null : db.moodLog.last['mood'],
  };
}
