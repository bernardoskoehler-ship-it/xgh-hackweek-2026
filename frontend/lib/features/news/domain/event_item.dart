/// Próximo evento: data curta, nome e local.
class EventItem {
  const EventItem({required this.id, required this.date, required this.title, required this.location});

  factory EventItem.fromJson(Map<String, dynamic> json) => EventItem(
        id: json['id'] as String,
        date: json['date'] as String,
        title: json['title'] as String,
        location: json['location'] as String,
      );

  final String id;

  /// Ex.: "12/12".
  final String date;
  final String title;
  final String location;

  Map<String, dynamic> toJson() => {'id': id, 'date': date, 'title': title, 'location': location};
}
