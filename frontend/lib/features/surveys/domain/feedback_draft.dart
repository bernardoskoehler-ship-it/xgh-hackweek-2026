/// Sugestão escrita no formulário, antes do envio.
class FeedbackDraft {
  const FeedbackDraft({
    required this.subject,
    required this.message,
    required this.anonymous,
    this.authorName,
  });

  factory FeedbackDraft.fromJson(Map<String, dynamic> json) => FeedbackDraft(
        subject: json['subject'] as String,
        message: json['message'] as String,
        anonymous: json['anonymous'] as bool? ?? json['author'] == null,
        authorName: json['author'] as String?,
      );

  final String subject;
  final String message;
  final bool anonymous;

  /// Nome de quem envia; ignorado quando [anonymous].
  final String? authorName;

  /// Anônima: o corpo enviado não leva o nome.
  Map<String, dynamic> toJson() => {
        'subject': subject,
        'message': message,
        'anonymous': anonymous,
        if (!anonymous && authorName != null) 'author': authorName,
      };
}
