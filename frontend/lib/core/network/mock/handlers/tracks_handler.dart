import '../../api_response.dart';
import '../mock_database.dart';
import '../mock_handler.dart';

/// Trilhas: GET /tracks, POST /tracks/{id}/start e POST /tracks/{id}/advance.
/// Tudo em memória: o GET seguinte já mostra o progresso novo.
List<MockHandler> tracksHandlers(MockDatabase db) => [
      MockRoute('GET', '/tracks', (_) {
        final stats = db.trackStats;
        return ApiResponse.ok({
          ...db.tracksPage,
          'studyHours': (stats['studyMinutes'] as int) ~/ 60,
          'yearProgress': (stats['yearProgress'] as double).round(),
          'tracks': db.tracks,
        });
      }),
      MockRoute('POST', '/tracks/{id}/start', (req) {
        final track = MockDatabase.findById(db.tracks, req.params['id']!);
        if (track == null) return const ApiResponse.error(404, 'Trilha não encontrada');
        if (track['progress'] as int > 0) return const ApiResponse.error(400, 'Esta trilha já foi iniciada');
        _addProgress(db, track, 5);
        return ApiResponse.ok(track);
      }),
      MockRoute('POST', '/tracks/{id}/advance', (req) {
        final track = MockDatabase.findById(db.tracks, req.params['id']!);
        if (track == null) return const ApiResponse.error(404, 'Trilha não encontrada');
        final progress = track['progress'] as int;
        if (progress >= 100) return const ApiResponse.error(400, 'Esta trilha já foi concluída');

        // Conta o tempo do módulo atual como estudo
        final modules = track['modules'] as List;
        final current = modules[(progress * modules.length ~/ 100).clamp(0, modules.length - 1)] as Map;
        db.trackStats['studyMinutes'] = (db.trackStats['studyMinutes'] as int) + (current['minutes'] as int);

        // Soma um módulo; a sobra do arredondamento fecha em 100%
        _addProgress(db, track, (100 / modules.length).round());
        return ApiResponse.ok(track);
      }),
    ];

// Atualiza a trilha e o progresso geral do ano (peso = nº de módulos)
void _addProgress(MockDatabase db, Map<String, dynamic> track, int delta) {
  final before = track['progress'] as int;
  final after = (before + delta).clamp(0, 100);
  track['progress'] = after;

  final totalModules = db.tracks.fold<int>(0, (sum, t) => sum + (t['modules'] as List).length);
  final weight = (track['modules'] as List).length / totalModules;
  db.trackStats['yearProgress'] = ((db.trackStats['yearProgress'] as double) + (after - before) * weight).clamp(0.0, 100.0);
}
