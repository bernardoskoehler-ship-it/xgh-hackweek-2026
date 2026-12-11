/// Onde a sessão fica guardada (navegador, memória...).
abstract interface class SessionStore {
  String? read();
  void write(String value);
  void clear();
}
