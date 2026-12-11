import 'tracks_page_data.dart';

/// Totais dos cartões de resumo, da evolução e da faixa "Continue".
class TracksSummary {
  const TracksSummary({
    required this.inProgress,
    required this.available,
    required this.completed,
    required this.completedTitles,
    required this.studyHours,
    required this.certificates,
    required this.yearProgress,
    required this.continueTrack,
  });

  final int inProgress;
  final int available;
  final int completed;

  /// Títulos das concluídas (aparecem no cartão "Concluídas").
  final List<String> completedTitles;
  final int studyHours;
  final int certificates;
  final int yearProgress;

  /// Trilha em andamento mais avançada; nula se não houver.
  final TrackItem? continueTrack;
}

/// Calcula o resumo a partir dos dados (nada fixo na tela).
class TracksSummaryCalculator {
  const TracksSummaryCalculator();

  TracksSummary calculate(TracksPageData data) {
    final tracks = data.tracks;
    final completed = [for (final t in tracks) if (t.isCompleted) t];
    final inProgress = [for (final t in tracks) if (t.isInProgress) t];

    TrackItem? continueTrack;
    for (final t in inProgress) {
      if (continueTrack == null || t.progress > continueTrack.progress) continueTrack = t;
    }

    return TracksSummary(
      inProgress: inProgress.length,
      available: tracks.length,
      completed: completed.length,
      completedTitles: [for (final t in completed) t.title],
      studyHours: data.studyHours,
      // Cada trilha concluída emite um certificado
      certificates: completed.length,
      yearProgress: data.yearProgress,
      continueTrack: continueTrack,
    );
  }
}
