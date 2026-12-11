# Nexus · back-end

API em Java 21 + Spring Boot 4. Os contratos estão em [`docs/api/`](../docs/api/) e as tabelas são criadas pelo Flyway a partir de [`src/main/resources/db/migration/`](src/main/resources/db/migration/).

## Rodar localmente

Na raiz do repositório, na primeira vez: `cp .env.example .env` e troque o `JWT_SECRET` por uma frase sua com 32 caracteres ou mais.

1. **Tudo junto (banco + API):** `docker compose up -d --build`.
2. **Programando a API:** suba só o banco com `docker compose up -d mysql` e rode a API pela IDE ou, dentro de `backend/`, com:
   ```bash
   DB_PASSWORD=senha_local JWT_SECRET=uma-frase-longa-com-mais-de-32-caracteres ./mvnw spring-boot:run
   ```
   - `DB_PASSWORD` é a senha do `.env.example`. Se você trocou a senha no seu `.env`, use a sua.
   - `JWT_SECRET` precisa ter **32 caracteres ou mais**. Sem ele, a API não sobe, de propósito: não existe chave padrão.
3. Acessar:
   - **API:** http://localhost:8080/api/v1
   - **Swagger:** http://localhost:8080/swagger-ui.html

Banco zerado: `docker compose down -v` e subir de novo. O Flyway recria tudo.

## O que está pronto

Todas as rotas da tabela de [`docs/api/README.md`](../docs/api/README.md), núcleo e extras:

| Pacote | Rotas | Contrato |
|---|---|---|
| `auth` | `POST /auth/login`, `GET /auth/me` | auth.md |
| `home` | `GET /home` (todos os blocos, inclusive os cartões de gestor e RH) | home.md |
| `people` e `org` | organograma, perfil, responsabilidades, cadastro, edição, status, unidades, cargos e times | pessoas.md |
| `paths` | catálogo, trilha, inscrição, curso, módulos, quiz, atribuição, "Meu time" e relatório | trilhas.md |
| `comms` | humor, humor do time, cultura, notícias e sugestões | comunicacao.md |

As regras de negócio ficam nos services, cada uma com teste automático:

| Regra | Onde | Teste |
|---|---|---|
| Hierarquia sem ciclos (RN04) | `PeopleService.checkNoCycle` | `PeopleApiTest.managerThatWouldCreateACycleIs409` |
| Só o gestor direto edita responsabilidades (RN08) | `PeopleService.replaceResponsibilities` | `PeopleApiTest.onlyTheDirectManagerCanEditResponsibilities` |
| Onboarding atribuído no cadastro (RF33) | `PeopleService.create` | `PeopleApiTest.createdPersonGetsOnboardingAndCanLogIn` |
| Curso concluído = módulos + quiz aprovado (RN33) | `ProgressService.completeCourseIfDone` | `PathsApiTest.finishingACourseNeedsAllModulesAndAPassingQuiz` |
| Gestor vê progresso, nunca notas (RN18, RN20) | `PathsService.teamProgress` e `completion` | `PathsApiTest.managerSeesDirectReportsProgressWithoutScores` |
| Sugestão anônima sem autor no banco (RN31) | `CommsService.suggest` | `CommsApiTest.anonymousSuggestionStoresNoAuthor` |
| Média do humor só com 3 respostas ou mais (RN28) | `CommsService.teamMood` | `CommsApiTest.teamMoodNeedsThreeAnswers` |

Status e progresso das trilhas nunca são gravados: o `ProgressService` calcula a cada leitura. "Hoje" vem de um `Clock` no fuso de Brasília; nos testes ele fica fixo em 10/12/2026 (`nexus.clock.fixed`).

## Login

O Flyway carrega os dados de exemplo (`V2__dados_exemplo.sql`): os mesmos usuários e IDs dos contratos, todos com a senha `Senha@123`. O Lucas Neri está inativo, de propósito.

```bash
curl -X POST http://localhost:8080/api/v1/auth/login -H "Content-Type: application/json" \
  -d '{"email": "ana.souza@empresa.com", "password": "Senha@123"}'
```

No Swagger, cole o `accessToken` no botão **Authorize**. Nos controllers, quem está logado chega com `@AuthenticationPrincipal CurrentUser me`.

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
- **Consultas:** as entidades JPA servem ao login; os módulos usam `JdbcClient` com SQL direto, que é mais curto para as leituras com junções.
- **Permissão por perfil:** use `@PreAuthorize("hasRole('RH')")` no controller. Regras que dependem de quem é quem (por exemplo, o gestor direto) ficam no service.
