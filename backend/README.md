# Nexus · back-end

API em Java 21 + Spring Boot 4. Os contratos estão em [`docs/api/`](../docs/api/) e as tabelas são criadas pelo Flyway a partir de [`src/main/resources/db/migration/`](src/main/resources/db/migration/).

## Rodar localmente

1. Subir o MySQL, na raiz do repositório: `cp .env.example .env` (só na primeira vez) e depois `docker compose up -d`.
2. Rodar a API, dentro de `backend/`:
   ```bash
   DB_PASSWORD=senha_local ./mvnw spring-boot:run
   ```
   Isso usa a senha do `.env.example`. Se você trocou a senha no seu `.env`, use a sua.
3. Acessar:
   - **API:** http://localhost:8080/api/v1
   - **Swagger:** http://localhost:8080/swagger-ui.html

Banco zerado: `docker compose down -v` e subir de novo. O Flyway recria tudo.

## Testes

```bash
./mvnw verify
```

Os testes sobem um MySQL 8.4 próprio pelo Testcontainers, então **o Docker precisa estar rodando**. Não usam o banco do compose.

## Regras rápidas

- **Controller:** mapeia só `/people`, `/paths` etc. O prefixo `/api/v1` é colocado sozinho (`WebConfig`).
- **Erros:** o service lança `ApiException(ErrorCode.X)`. O `GlobalExceptionHandler` devolve `{code, message, fields}` como no contrato.
- **Banco:**
  - mudou o banco? Crie um arquivo novo, `V3__descricao.sql`;
  - **nunca edite uma migração que já rodou**;
  - `ddl-auto=validate`: a entidade tem que bater com a tabela.
- **Permissão por perfil:** use `@PreAuthorize("hasRole('RH')")` no controller. Regras que dependem de quem é quem (por exemplo, o gestor direto) ficam no service.
