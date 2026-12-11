/// Assunto e a área que cuida dele (ex.: Acessos e equipamentos / TI).
class ContactItem {
  const ContactItem({required this.subject, required this.owner});

  factory ContactItem.fromJson(Map<String, dynamic> json) =>
      ContactItem(subject: json['subject'] as String, owner: json['owner'] as String);

  final String subject;
  final String owner;
}
