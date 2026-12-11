import 'track_item.dart';
import 'track_kind.dart';

/// Filtros da lista de trilhas, cada um com a sua regra. Para um filtro
/// novo, basta incluí-lo aqui: a linha de pílulas usa esta lista.
enum TrackFilter {
  all('Todas'),
  inProgress('Em andamento'),
  mandatory('Obrigatórias'),
  career('Carreira'),
  completed('Concluídas');

  const TrackFilter(this.label);

  final String label;

  bool matches(TrackItem track) => switch (this) {
        all => true,
        inProgress => track.isInProgress,
        mandatory => track.kind == TrackKind.mandatory,
        career => track.kind == TrackKind.career,
        completed => track.isCompleted,
      };
}
