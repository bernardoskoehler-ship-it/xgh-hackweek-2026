/// Certificado emitido: título e data já formatada.
class Certificate {
  const Certificate({required this.title, required this.date});

  factory Certificate.fromJson(Map<String, dynamic> json) =>
      Certificate(title: json['title'] as String, date: json['date'] as String);

  final String title;
  final String date;

  Map<String, dynamic> toJson() => {'title': title, 'date': date};
}
