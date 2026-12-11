/// Iniciais de um nome: primeira letra do primeiro e do último nome.
String initialsOf(String name) {
  final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
  if (parts.isEmpty) return '';
  final first = parts.first[0];
  return (parts.length == 1 ? first : first + parts.last[0]).toUpperCase();
}
