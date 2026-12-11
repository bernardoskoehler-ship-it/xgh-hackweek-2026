import 'org_position_data.dart';

/// Feedback recebido: quem escreveu e o texto.
class ReceivedFeedback {
  const ReceivedFeedback({required this.author, required this.text});

  factory ReceivedFeedback.fromJson(Map<String, dynamic> json) => ReceivedFeedback(
        author: CareerPerson.fromJson(json['author'] as Map<String, dynamic>),
        text: json['text'] as String,
      );

  final CareerPerson author;
  final String text;

  Map<String, dynamic> toJson() => {'authorId': author.id, 'author': author.toJson(), 'text': text};
}
