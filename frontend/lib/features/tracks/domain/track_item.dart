import '../../../core/text/remove_accents.dart';
import 'track_icon.dart';
import 'track_kind.dart';
import 'track_module.dart';

/// Trilha de capacitação. [progress] vai de 0 a 100.
class TrackItem {
  const TrackItem({
    required this.id,
    required this.title,
    required this.description,
    required this.kind,
    required this.icon,
    required this.duration,
    required this.level,
    required this.progress,
    required this.modules,
  });

  factory TrackItem.fromJson(Map<String, dynamic> json) => TrackItem(
        id: json['id'] as String,
        title: json['title'] as String,
        description: json['description'] as String,
        kind: TrackKind.fromJson(json['kind'] as String),
        icon: TrackIcon.fromJson(json['icon'] as String?),
        duration: json['duration'] as String,
        level: json['level'] as String,
        progress: (json['progress'] as num).round().clamp(0, 100),
        modules: [
          for (final m in json['modules'] as List) TrackModule.fromJson(m as Map<String, dynamic>),
        ],
      );

  final String id;
  final String title;
  final String description;
  final TrackKind kind;
  final TrackIcon icon;

  /// Carga horária já formatada (ex.: "4 h 30").
  final String duration;
  final String level;
  final int progress;
  final List<TrackModule> modules;

  bool get isCompleted => progress >= 100;
  bool get isInProgress => progress > 0 && progress < 100;
  bool get isNotStarted => progress <= 0;

  /// Progresso de 0.0 a 1.0, para as barras.
  double get fraction => progress / 100;

  /// Posição (começando em 0) do módulo em que a pessoa está.
  int get currentModuleIndex =>
      modules.isEmpty ? 0 : (progress * modules.length ~/ 100).clamp(0, modules.length - 1);

  TrackModule? get currentModule => modules.isEmpty ? null : modules[currentModuleIndex];

  /// Busca no título e na descrição, sem diferenciar maiúsculas e acentos.
  bool matches(String query) {
    final needle = removeAccents(query.trim());
    if (needle.isEmpty) return true;
    return removeAccents(title).contains(needle) || removeAccents(description).contains(needle);
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'kind': kind.toJson(),
        'icon': icon.toJson(),
        'duration': duration,
        'level': level,
        'progress': progress,
        'modules': [for (final m in modules) m.toJson()],
      };
}
