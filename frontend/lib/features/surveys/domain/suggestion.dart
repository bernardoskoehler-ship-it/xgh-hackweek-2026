/// Sugestão enviada e o status dela (ex.: Em análise).
class Suggestion {
  const Suggestion({required this.id, required this.subject, required this.status});

  factory Suggestion.fromJson(Map<String, dynamic> json) => Suggestion(
        id: json['id'] as String,
        subject: json['subject'] as String,
        status: json['status'] as String,
      );

  final String id;
  final String subject;
  final String status;

  Map<String, dynamic> toJson() => {'id': id, 'subject': subject, 'status': status};
}
