import '../../../../core/validation/validator.dart';

/// E-mail: obrigatório e com "@".
class EmailValidator extends ValidatorChain {
  const EmailValidator()
      : super(const [RequiredValidator(message), ContainsValidator('@', message)]);

  static const message = 'Informe um e-mail válido';
}
