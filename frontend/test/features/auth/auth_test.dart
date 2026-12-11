import 'package:devs_web_nexora/core/network/api_exception.dart';
import 'package:devs_web_nexora/core/network/mock/mock_api_client.dart';
import 'package:devs_web_nexora/core/network/mock/mock_config.dart';
import 'package:devs_web_nexora/features/auth/data/api_auth_repository.dart';
import 'package:devs_web_nexora/features/auth/data/memory_session_store.dart';
import 'package:devs_web_nexora/features/auth/domain/auth_session.dart';
import 'package:devs_web_nexora/features/auth/domain/validators/email_validator.dart';
import 'package:devs_web_nexora/features/auth/domain/validators/password_validator.dart';
import 'package:devs_web_nexora/features/auth/presentation/forgot_password_controller.dart';
import 'package:devs_web_nexora/features/auth/presentation/login_controller.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final repository = ApiAuthRepository(MockApiClient.nexus(config: MockConfig.instant));

  group('validadores', () {
    test('EmailValidator: obrigatório e com "@"', () {
      const v = EmailValidator();
      expect(v.validate(''), EmailValidator.message);
      expect(v.validate('ana'), EmailValidator.message);
      expect(v.validate(' ana@nexus.example '), isNull);
    });

    test('PasswordValidator: obrigatório e mínimo 6', () {
      const v = PasswordValidator();
      expect(v.validate(null), PasswordValidator.message);
      expect(v.validate('12345'), PasswordValidator.message);
      expect(v.validate('123456'), isNull);
    });
  });

  test('repositório converte 401 em UnauthorizedException', () {
    expect(
      repository.login(email: 'ana@nexus.example', password: 'erro123'),
      throwsA(isA<UnauthorizedException>()),
    );
  });

  test('LoginController inicia a sessão e a sessão sobrevive a um novo AuthSession (F5)', () async {
    final store = MemorySessionStore();
    final controller = LoginController(repository: repository, session: AuthSession(store));

    expect(await controller.login(email: 'ana@nexus.example', password: '123456'), isTrue);
    final reloaded = AuthSession(store);
    expect(reloaded.isLoggedIn, isTrue);
    expect(reloaded.user?.name, 'Ana');

    reloaded.clear();
    expect(AuthSession(store).isLoggedIn, isFalse);
  });

  test('ForgotPasswordController envia o link com e-mail válido', () async {
    final controller = ForgotPasswordController(repository: repository);
    expect(await controller.sendResetLink('sem-arroba'), isFalse);
    expect(controller.errorMessage, EmailValidator.message);
    expect(await controller.sendResetLink('ana@nexus.example'), isTrue);
  });
}
