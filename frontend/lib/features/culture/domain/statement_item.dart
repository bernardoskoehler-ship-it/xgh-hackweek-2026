/// Rótulo e frase curta (ex.: Missão / Desenvolver pessoas).
class StatementItem {
  const StatementItem({required this.label, required this.text});

  factory StatementItem.fromJson(Map<String, dynamic> json) =>
      StatementItem(label: json['label'] as String, text: json['text'] as String);

  final String label;
  final String text;
}
