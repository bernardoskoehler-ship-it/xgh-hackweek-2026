import '../../../core/text/initials.dart';
import '../../../core/text/remove_accents.dart';
import 'department.dart';

/// Pessoa da empresa (vem da API em lista plana, com o id do gestor).
class OrgPerson {
  const OrgPerson({
    required this.id,
    required this.name,
    required this.role,
    required this.department,
    required this.email,
    this.managerId,
    this.photoUrl,
  });

  factory OrgPerson.fromJson(Map<String, dynamic> json) => OrgPerson(
        id: json['id'] as String,
        name: json['name'] as String,
        role: json['role'] as String,
        department: Department.fromJson(json['department'] as String),
        email: json['email'] as String,
        managerId: json['managerId'] as String?,
        photoUrl: json['photoUrl'] as String?,
      );

  final String id;
  final String name;
  final String role;
  final Department department;
  final String email;

  /// Nulo na raiz (CEO).
  final String? managerId;

  /// Foto; nula = mostrar as iniciais.
  final String? photoUrl;

  /// Primeira letra do primeiro e do último nome (ex.: Helena Rocha -> HR).
  String get initials => initialsOf(name);

  /// Combina com a busca? Compara nome, cargo, time e e-mail sem acentos.
  bool matches(String query) {
    final needle = removeAccents(query.trim());
    if (needle.isEmpty) return true;
    return [name, role, department.label, email].any((field) => removeAccents(field).contains(needle));
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'role': role,
        'department': department.toJson(),
        'managerId': managerId,
        'email': email,
        'photoUrl': photoUrl,
      };
}
