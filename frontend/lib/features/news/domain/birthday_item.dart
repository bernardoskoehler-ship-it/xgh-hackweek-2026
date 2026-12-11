/// Aniversariante da empresa (ex.: Carla / Hoje faz 10 anos).
class BirthdayItem {
  const BirthdayItem({required this.name, required this.detail});

  factory BirthdayItem.fromJson(Map<String, dynamic> json) =>
      BirthdayItem(name: json['name'] as String, detail: json['detail'] as String);

  final String name;
  final String detail;

  Map<String, dynamic> toJson() => {'name': name, 'detail': detail};
}
