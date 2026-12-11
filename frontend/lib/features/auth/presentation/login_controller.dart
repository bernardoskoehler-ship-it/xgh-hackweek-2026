import 'package:flutter/foundation.dart';

import '../../../core/network/api_error_message.dart';
import '../../../core/state/view_status.dart';
import '../../../core/validation/validator.dart';
import '../domain/auth_repository.dart';
import '../domain/auth_session.dart';
import '../domain/validators/email_validator.dart';
import '../domain/validators/password_validator.dart';

/// Regras do login: valida, autentica e inicia a sessão.
class LoginController extends ChangeNotifier {
  LoginController({
    required this._repository,
    required this._session,
    this.emailValidator = const EmailValidator(),
    this.passwordValidator = const PasswordValidator(),
  });

  final AuthRepository _repository;
  final AuthSession _session;
  final Validator emailValidator;
  final Validator passwordValidator;

  ViewStatus _status = ViewStatus.initial;
  String? _errorMessage;
  bool _disposed = false;

  ViewStatus get status => _status;
  String? get errorMessage => _errorMessage;

  /// Botão em carregamento até a navegação (inclui o sucesso, para não piscar).
  bool get isBusy => _status == ViewStatus.loading || _status == ViewStatus.success;

  /// Faz o login. Devolve true se deu certo; senão [errorMessage] explica o motivo.
  Future<bool> login({required String email, required String password}) async {
    if (isBusy) return false;
    final invalid = emailValidator.validate(email) ?? passwordValidator.validate(password);
    if (invalid != null) return _fail(invalid);

    _set(ViewStatus.loading);
    try {
      final result = await _repository.login(email: email.trim(), password: password);
      _session.start(result);
      _set(ViewStatus.success);
      return true;
    } catch (error) {
      return _fail(friendlyErrorMessage(error, unauthorized: 'E-mail ou senha incorretos'));
    }
  }

  bool _fail(String message) {
    _errorMessage = message;
    _set(ViewStatus.error);
    return false;
  }

  void _set(ViewStatus status) {
    _status = status;
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
