import '../../../../core/validation/validator.dart';

/// Senha: obrigatória e com no mínimo 6 caracteres.
class PasswordValidator extends ValidatorChain {
  const PasswordValidator()
      : super(const [RequiredValidator(message), MinLengthValidator(minLength, message)]);

  static const minLength = 6;
  static const message = 'A senha deve ter 6 caracteres ou mais';
}
