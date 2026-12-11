/// Marco dos primeiros 90 dias (ex.: Dia 30 / Primeira entrega).
class MilestoneItem {
  const MilestoneItem({required this.label, required this.description});

  factory MilestoneItem.fromJson(Map<String, dynamic> json) =>
      MilestoneItem(label: json['label'] as String, description: json['description'] as String);

  final String label;
  final String description;
}
