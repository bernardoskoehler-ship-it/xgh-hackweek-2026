import 'dart:js_interop';

import '../domain/session_store.dart';

/// Sessão no sessionStorage do navegador: sobrevive ao F5 e some ao fechar a aba.
class BrowserSessionStore implements SessionStore {
  const BrowserSessionStore();

  static const _key = 'nexus.session';

  @override
  String? read() => _sessionStorage.getItem(_key);

  @override
  void write(String value) => _sessionStorage.setItem(_key, value);

  @override
  void clear() => _sessionStorage.removeItem(_key);
}

@JS('sessionStorage')
external _Storage get _sessionStorage;

// Parte da API Storage do navegador que o site usa
extension type _Storage._(JSObject _) implements JSObject {
  external String? getItem(String key);
  external void setItem(String key, String value);
  external void removeItem(String key);
}
