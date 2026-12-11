/// Prazo próximo: dia, mês abreviado, nome e tipo.
class Deadline {
  const Deadline({required this.day, required this.month, required this.title, required this.detail});

  factory Deadline.fromJson(Map<String, dynamic> json) => Deadline(
        day: json['day'] as String,
        month: json['month'] as String,
        title: json['title'] as String,
        detail: json['detail'] as String,
      );

  final String day;
  final String month;
  final String title;
  final String detail;

  Map<String, dynamic> toJson() => {'day': day, 'month': month, 'title': title, 'detail': detail};
}
