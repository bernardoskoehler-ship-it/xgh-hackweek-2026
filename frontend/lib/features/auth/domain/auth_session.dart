import 'dart:convert';

import 'package:flutter/foundation.dart';

import 'auth_result.dart';
import 'session_store.dart';
import 'user.dart';

/// Sessão mockada: guarda token e usuário e sobrevive ao F5 via [SessionStore].
class AuthSession extends ChangeNotifier {
  AuthSession(this._store) {
    _restore();
  }

  final SessionStore _store;
  AuthResult? _current;

  bool get isLoggedIn => _current != null;
  String? get token => _current?.token;
  User? get user => _current?.user;

  /// Inicia a sessão depois do login.
  void start(AuthResult result) {
    _current = result;
    _store.write(jsonEncode(result.toJson()));
    notifyListeners();
  }

  /// Encerra a sessão (botão "Sair").
  void clear() {
    _current = null;
    _store.clear();
    notifyListeners();
  }

  // Lê a sessão salva; descarta se estiver corrompida
  void _restore() {
    final raw = _store.read();
    if (raw == null) return;
    try {
      _current = AuthResult.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      _store.clear();
    }
  }
}
