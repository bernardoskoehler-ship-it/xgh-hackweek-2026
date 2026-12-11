import 'package:flutter/foundation.dart';

import '../../../core/network/api_error_message.dart';
import '../../../core/state/view_status.dart';
import '../../../core/validation/validator.dart';
import '../domain/auth_repository.dart';
import '../domain/validators/email_validator.dart';

/// Regras da recuperação de senha: valida o e-mail e pede o link à API.
class ForgotPasswordController extends ChangeNotifier {
  ForgotPasswordController({
    required this._repository,
    this.emailValidator = const EmailValidator(),
  });

  final AuthRepository _repository;
  final Validator emailValidator;

  ViewStatus _status = ViewStatus.initial;
  String? _errorMessage;
  bool _disposed = false;

  ViewStatus get status => _status;
  String? get errorMessage => _errorMessage;
  bool get isLoading => _status == ViewStatus.loading;

  /// Envia o link. Devolve true se deu certo; senão [errorMessage] explica.
  Future<bool> sendResetLink(String email) async {
    if (isLoading) return false;
    final invalid = emailValidator.validate(email);
    if (invalid != null) return _fail(invalid);

    _set(ViewStatus.loading);
    try {
      await _repository.sendResetLink(email.trim());
      _set(ViewStatus.success);
      return true;
    } catch (error) {
      return _fail(friendlyErrorMessage(error));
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
