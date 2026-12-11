/// Ajustes da API mockada: atraso simulado e chance de erro de rede.
class MockConfig {
  const MockConfig({
    this.minDelay = const Duration(milliseconds: 400),
    this.maxDelay = const Duration(milliseconds: 900),
    this.failRate = 0,
  }) : assert(failRate >= 0 && failRate <= 1);

  /// Sem atraso e sem falhas (útil em testes).
  static const instant = MockConfig(minDelay: Duration.zero, maxDelay: Duration.zero);

  final Duration minDelay;
  final Duration maxDelay;

  /// De 0 a 1: chance de cada chamada lançar NetworkException.
  final double failRate;
}
