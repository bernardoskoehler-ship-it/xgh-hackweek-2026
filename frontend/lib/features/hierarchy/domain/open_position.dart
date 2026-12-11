import 'department.dart';

/// Vaga aberta, ligada ao gestor que vai liderá-la.
class OpenPosition {
  const OpenPosition({required this.id, required this.role, required this.department, required this.managerId});

  factory OpenPosition.fromJson(Map<String, dynamic> json) => OpenPosition(
        id: json['id'] as String,
        role: json['role'] as String,
        department: Department.fromJson(json['department'] as String),
        managerId: json['managerId'] as String,
      );

  final String id;
  final String role;
  final Department department;
  final String managerId;

  Map<String, dynamic> toJson() => {
        'id': id,
        'role': role,
        'department': department.toJson(),
        'managerId': managerId,
      };
}
