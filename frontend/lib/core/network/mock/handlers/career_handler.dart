import '../../api_response.dart';
import '../mock_database.dart';
import '../mock_handler.dart';

/// Status aceitos no PUT (iguais aos do enum PdiStatus do site).
const _pdiStatuses = {'nao-iniciada', 'em-andamento', 'concluida'};

/// Página PDI: GET /career e PUT /career/pdi/{id} (muda o status da meta).
List<MockHandler> careerHandlers(MockDatabase db) => [
      MockRoute('GET', '/career', (_) {
        final career = db.career;
        final me = MockDatabase.findById(db.hierarchyPeople, career['personId'] as String);
        if (me == null) return const ApiResponse.error(404, 'Pessoa não encontrada');

        // Superiores, do topo até o gestor direto, e colegas do mesmo gestor
        final chain = <Map<String, dynamic>>[];
        var managerId = me['managerId'] as String?;
        while (managerId != null && chain.length < db.hierarchyPeople.length) {
          final manager = MockDatabase.findById(db.hierarchyPeople, managerId);
          if (manager == null) break;
          chain.insert(0, manager);
          managerId = manager['managerId'] as String?;
        }
        final peers = [
          for (final p in db.hierarchyPeople)
            if (p['managerId'] == me['managerId'] && p['id'] != me['id']) p,
        ];

        return ApiResponse.ok({
          ...career,
          'profile': {
            ...career['profile'] as Map<String, dynamic>,
            'name': me['name'],
            'email': me['email'],
            'photoUrl': me['photoUrl'],
            'manager': chain.isEmpty ? null : chain.last['name'],
          },
          'org': {'chain': chain, 'me': me, 'peers': peers},
          // Mesmas trilhas (e progresso) da página Trilhas
          'tracks': [
            for (final t in db.tracks)
              if ((t['progress'] as int) > 0 && (t['progress'] as int) < 100)
                {'id': t['id'], 'title': t['title'], 'value': t['progress']},
          ],
          'feedbacks': [
            for (final f in career['feedbacks'] as List)
              {...f as Map<String, dynamic>, 'author': MockDatabase.findById(db.hierarchyPeople, f['authorId'] as String)},
          ],
        });
      }),
      MockRoute('PUT', '/career/pdi/{id}', (req) {
        final goal = MockDatabase.findById((db.career['pdi'] as List).cast<Map<String, dynamic>>(), req.params['id']!);
        if (goal == null) return const ApiResponse.error(404, 'Meta não encontrada');
        final status = req.field('status');
        if (!_pdiStatuses.contains(status)) return const ApiResponse.error(400, 'Status inválido');
        goal['status'] = status;
        return ApiResponse.ok(goal);
      }),
    ];
