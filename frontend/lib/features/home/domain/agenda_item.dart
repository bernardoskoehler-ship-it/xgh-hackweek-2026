/// Compromisso da agenda: título e quando acontece.
class AgendaItem {
  const AgendaItem({required this.title, required this.when});

  factory AgendaItem.fromJson(Map<String, dynamic> json) =>
      AgendaItem(title: json['title'] as String, when: json['when'] as String);

  final String title;
  final String when;

  Map<String, dynamic> toJson() => {'title': title, 'when': when};
}
