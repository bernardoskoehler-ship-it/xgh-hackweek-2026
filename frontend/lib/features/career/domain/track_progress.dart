/// Trilha em andamento (mesmo progresso da página Trilhas, 0 a 100).
class TrackProgress {
  const TrackProgress({required this.id, required this.title, required this.value});

  factory TrackProgress.fromJson(Map<String, dynamic> json) => TrackProgress(
        id: json['id'] as String,
        title: json['title'] as String,
        value: (json['value'] as num).round().clamp(0, 100),
      );

  final String id;
  final String title;
  final int value;

  double get fraction => value / 100;

  Map<String, dynamic> toJson() => {'id': id, 'title': title, 'value': value};
}
