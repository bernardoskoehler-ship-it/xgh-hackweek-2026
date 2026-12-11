import '../domain/session_store.dart';

/// Sessão só em memória (testes e plataformas sem navegador).
class MemorySessionStore implements SessionStore {
  MemorySessionStore([this._value]);

  String? _value;

  @override
  String? read() => _value;

  @override
  void write(String value) => _value = value;

  @override
  void clear() => _value = null;
}
