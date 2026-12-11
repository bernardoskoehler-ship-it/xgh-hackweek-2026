import 'pdi_status.dart';

/// Meta do PDI: título, prazo, observação opcional e status.
class PdiGoal {
  const PdiGoal({required this.id, required this.title, required this.deadline, required this.status, this.note});

  factory PdiGoal.fromJson(Map<String, dynamic> json) => PdiGoal(
        id: json['id'] as String,
        title: json['title'] as String,
        deadline: json['deadline'] as String,
        note: json['note'] as String?,
        status: PdiStatus.fromJson(json['status'] as String),
      );

  final String id;
  final String title;

  /// Prazo já formatado (ex.: "mar/2026").
  final String deadline;
  final String? note;
  final PdiStatus status;

  PdiGoal copyWith({PdiStatus? status}) =>
      PdiGoal(id: id, title: title, deadline: deadline, note: note, status: status ?? this.status);

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'deadline': deadline,
        'note': note,
        'status': status.toJson(),
      };
}
