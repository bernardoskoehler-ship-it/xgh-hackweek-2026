import '../../../core/text/initials.dart';
import '../../hierarchy/domain/department.dart';

/// Pessoa da empresa (mesmos dados da Hierarquia).
class CareerPerson {
  const CareerPerson({
    required this.id,
    required this.name,
    required this.role,
    required this.department,
    this.photoUrl,
  });

  factory CareerPerson.fromJson(Map<String, dynamic> json) => CareerPerson(
        id: json['id'] as String,
        name: json['name'] as String,
        role: json['role'] as String,
        department: Department.fromJson(json['department'] as String),
        photoUrl: json['photoUrl'] as String?,
      );

  final String id;
  final String name;
  final String role;

  /// Time (dá as cores do avatar).
  final Department department;
  final String? photoUrl;

  String get initials => initialsOf(name);

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'role': role,
        'department': department.toJson(),
        'photoUrl': photoUrl,
      };
}

/// Posição na organização: superiores (do topo ao gestor), a pessoa e os
/// colegas que têm o mesmo gestor.
class OrgPositionData {
  const OrgPositionData({required this.chain, required this.me, required this.peers});

  factory OrgPositionData.fromJson(Map<String, dynamic> json) => OrgPositionData(
        chain: [for (final p in json['chain'] as List) CareerPerson.fromJson(p as Map<String, dynamic>)],
        me: CareerPerson.fromJson(json['me'] as Map<String, dynamic>),
        peers: [for (final p in json['peers'] as List) CareerPerson.fromJson(p as Map<String, dynamic>)],
      );

  final List<CareerPerson> chain;
  final CareerPerson me;
  final List<CareerPerson> peers;

  /// Gestor direto; nulo para quem está no topo.
  CareerPerson? get manager => chain.isEmpty ? null : chain.last;

  Map<String, dynamic> toJson() => {
        'chain': [for (final p in chain) p.toJson()],
        'me': me.toJson(),
        'peers': [for (final p in peers) p.toJson()],
      };
}
