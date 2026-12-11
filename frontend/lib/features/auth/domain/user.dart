/// Pessoa logada no site.
class User {
  const User({required this.name, required this.role, required this.team, required this.email});

  factory User.fromJson(Map<String, dynamic> json) => User(
        name: json['name'] as String,
        role: json['role'] as String,
        team: json['team'] as String,
        email: json['email'] as String,
      );

  final String name;
  final String role;
  final String team;
  final String email;

  Map<String, dynamic> toJson() => {'name': name, 'role': role, 'team': team, 'email': email};
}
