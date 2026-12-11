/// Meta para chegar ao próximo nível, com o andamento (0 a 100).
class NextLevelRequirement {
  const NextLevelRequirement({required this.title, required this.value});

  factory NextLevelRequirement.fromJson(Map<String, dynamic> json) =>
      NextLevelRequirement(title: json['title'] as String, value: (json['value'] as num).round().clamp(0, 100));

  final String title;
  final int value;

  double get fraction => value / 100;

  Map<String, dynamic> toJson() => {'title': title, 'value': value};
}
