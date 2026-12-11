/// Regra de validação de um campo: devolve a mensagem de erro ou null se ok.
abstract interface class Validator {
  String? validate(String? value);
}

/// Aplica vários validadores em ordem e devolve o primeiro erro.
/// Nova regra = novo validador na lista, sem mexer nos existentes.
class ValidatorChain implements Validator {
  const ValidatorChain(this.validators);

  final List<Validator> validators;

  @override
  String? validate(String? value) {
    for (final validator in validators) {
      final error = validator.validate(value);
      if (error != null) return error;
    }
    return null;
  }
}

/// Campo obrigatório (ignora espaços).
class RequiredValidator implements Validator {
  const RequiredValidator(this.message);

  final String message;

  @override
  String? validate(String? value) => (value?.trim() ?? '').isEmpty ? message : null;
}

/// O texto precisa conter [pattern].
class ContainsValidator implements Validator {
  const ContainsValidator(this.pattern, this.message);

  final String pattern;
  final String message;

  @override
  String? validate(String? value) => (value?.trim() ?? '').contains(pattern) ? null : message;
}

/// O texto precisa ter pelo menos [min] caracteres.
class MinLengthValidator implements Validator {
  const MinLengthValidator(this.min, this.message);

  final int min;
  final String message;

  @override
  String? validate(String? value) => (value ?? '').length < min ? message : null;
}
