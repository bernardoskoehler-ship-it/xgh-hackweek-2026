import '../../../core/text/initials.dart';

/// Dados do cartão do perfil.
class CareerProfile {
  const CareerProfile({
    required this.name,
    required this.email,
    required this.role,
    required this.team,
    required this.status,
    required this.since,
    required this.level,
    this.manager,
    this.photoUrl,
  });

  factory CareerProfile.fromJson(Map<String, dynamic> json) => CareerProfile(
        name: json['name'] as String,
        email: json['email'] as String,
        role: json['role'] as String,
        team: json['team'] as String,
        status: json['status'] as String,
        since: json['since'] as String,
        level: json['level'] as String,
        manager: json['manager'] as String?,
        photoUrl: json['photoUrl'] as String?,
      );

  final String name;
  final String email;
  final String role;
  final String team;

  /// Situação (ex.: "Ativa").
  final String status;
  final String since;
  final String level;

  /// Nome do gestor direto; nulo para quem está no topo.
  final String? manager;
  final String? photoUrl;

  String get initials => initialsOf(name);

  Map<String, dynamic> toJson() => {
        'name': name,
        'email': email,
        'role': role,
        'team': team,
        'status': status,
        'since': since,
        'level': level,
        'manager': manager,
        'photoUrl': photoUrl,
      };
}
