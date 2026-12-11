/// Módulo de uma trilha.
class TrackModule {
  const TrackModule({required this.title, required this.minutes});

  factory TrackModule.fromJson(Map<String, dynamic> json) =>
      TrackModule(title: json['title'] as String, minutes: json['minutes'] as int);

  final String title;
  final int minutes;

  Map<String, dynamic> toJson() => {'title': title, 'minutes': minutes};
}
