/// Competência com o nível atual (0 a 100).
class Competency {
  const Competency({required this.name, required this.value});

  factory Competency.fromJson(Map<String, dynamic> json) =>
      Competency(name: json['name'] as String, value: (json['value'] as num).round().clamp(0, 100));

  final String name;
  final int value;

  double get fraction => value / 100;

  Map<String, dynamic> toJson() => {'name': name, 'value': value};
}
