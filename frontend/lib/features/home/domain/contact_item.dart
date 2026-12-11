/// Pessoa de referência e o papel dela para o colaborador.
class ContactItem {
  const ContactItem({required this.name, required this.role});

  factory ContactItem.fromJson(Map<String, dynamic> json) =>
      ContactItem(name: json['name'] as String, role: json['role'] as String);

  final String name;
  final String role;

  Map<String, dynamic> toJson() => {'name': name, 'role': role};
}
