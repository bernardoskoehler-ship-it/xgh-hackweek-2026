/// Aniversário ou chegada de um colega.
class BirthdayItem {
  const BirthdayItem({required this.name, required this.occasion});

  factory BirthdayItem.fromJson(Map<String, dynamic> json) =>
      BirthdayItem(name: json['name'] as String, occasion: json['occasion'] as String);

  final String name;
  final String occasion;

  Map<String, dynamic> toJson() => {'name': name, 'occasion': occasion};
}
