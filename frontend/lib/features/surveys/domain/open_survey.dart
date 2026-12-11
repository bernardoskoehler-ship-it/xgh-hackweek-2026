/// Pesquisa aberta (ex.: Clima mensal / Até 12/12).
class OpenSurvey {
  const OpenSurvey({required this.id, required this.title, required this.status});

  factory OpenSurvey.fromJson(Map<String, dynamic> json) => OpenSurvey(
        id: json['id'] as String,
        title: json['title'] as String,
        status: json['status'] as String,
      );

  final String id;
  final String title;
  final String status;

  Map<String, dynamic> toJson() => {'id': id, 'title': title, 'status': status};
}
