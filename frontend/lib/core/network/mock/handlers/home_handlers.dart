import '../../api_response.dart';
import '../mock_database.dart';
import '../mock_handler.dart';

/// GET /home: resumo montado a partir dos outros recursos.
List<MockHandler> homeHandlers(MockDatabase db) => [
      MockRoute('GET', '/home', (_) {
        final onboarding = db.culture['progress'] as Map<String, dynamic>;
        // Trilha em andamento mais avançada (a mesma de "Continue de onde parou")
        final inProgress = db.tracks.where((t) => (t['progress'] as int) > 0 && (t['progress'] as int) < 100).toList()
          ..sort((a, b) => (b['progress'] as int).compareTo(a['progress'] as int));
        final track = inProgress.isEmpty ? db.tracks.first : inProgress.first;
        final modules = track['modules'] as List;
        final progress = track['progress'] as int;
        final next = modules[(progress * modules.length ~/ 100).clamp(0, modules.length - 1)] as Map;
        return ApiResponse.ok({
          'userName': db.currentUser['name'],
          'role': db.currentUser['role'],
          'team': 'Time ${db.currentUser['team']}',
          'moods': db.moodOptions,
          'onboarding': {
            'label': onboarding['label'],
            'value': onboarding['value'],
            'nextStep': onboarding['nextStep'],
          },
          'track': {
            'label': track['title'],
            'value': progress / 100,
            'nextStep': 'Próxima aula: ${next['title']}',
          },
          'news': db.homeNews,
          'contacts': db.contacts,
          'agenda': db.agenda,
          'pending': db.pending,
          'birthdays': db.homeBirthdays,
        });
      }),
    ];
