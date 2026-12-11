# Contratos da API do Nexus

Estes arquivos são o acordo entre o back-end (Java + Spring Boot) e o app (Flutter). O back-end implementa exatamente o que está aqui. O app usa os exemplos de resposta como mock até a rota ficar pronta.

Se algo precisar mudar, a mudança vem primeiro para cá, num PR. Avise no grupo e marque no PR quem faz a tela afetada.

| Arquivo | O que tem |
|---|---|
| [auth.md](auth.md) | Login e usuário logado |
| [home.md](home.md) | Página inicial |
| [pessoas.md](pessoas.md) | Organograma, perfil, cadastro de pessoas, unidades, cargos e times |
| [trilhas.md](trilhas.md) | Trilhas, cursos, módulos, quiz, atribuições, progresso do time, relatório de conclusão e carreira |
| [comunicacao.md](comunicacao.md) | Humor, cultura, notícias e sugestões |

---

## Convenções

### Endereço
```
http://localhost:8080/api/v1
```
Todas as rotas abaixo são relativas a esse endereço. No ambiente de demonstração, só muda o host.

### Formato
- O corpo da requisição e da resposta é JSON, com `Content-Type: application/json`.
- Os nomes dos campos seguem o padrão **camelCase** (`progressPercent`, `dueDate`). No banco, o mesmo campo fica em snake_case (`progress_percent`, `due_date`).
- Os **IDs são números** (`Long` no Java, `BIGINT` no MySQL). Os exemplos antigos com `"u1"` e `"p3"` viraram `1` e `3`.
- **Data:** `"2026-12-09"`.
- **Data e hora:** ISO 8601 com fuso, `"2026-12-09T14:00:00-03:00"`. O fuso da aplicação é `America/Sao_Paulo`.
- **Progresso:** número inteiro de 0 a 100 (`progressPercent: 60`).
- Campo sem valor vem como `null`, não é omitido.
- Lista vazia vem como `[]`, nunca omitida.
- **Não há paginação** no MVP: as listas vêm completas.
- A **senha nunca volta** em nenhuma resposta.
- Os campos `label` vêm prontos do back-end ("Hoje", "Seg 9h", "Até 15/12", "Atrasado 2 dias"), para o app só mostrar.

### Autenticação
- `POST /auth/login` devolve um JWT assinado com HS256 e válido por **1 hora** (`expiresIn: 3600`).
- Claims do token: `sub` = id do usuário (texto, ex.: `"1"`), `role` = perfil, `iat` e `exp`.
- O token vai em todas as outras rotas:
  ```
  Authorization: Bearer <accessToken>
  ```
- **Não existe refresh token.** Quando o token expira, a API responde 401 e o app apaga o token e volta para a tela de login.
- A única rota aberta é `POST /auth/login`, e não existe rota de cadastro público: contas só são criadas pelo RH em `POST /people`.
- **Permissões são conferidas na API (RNF11).** O app esconde o que o perfil não pode ver, mas a API também bloqueia com 403.

### Perfis (`role`)
| Valor | Quem é |
|---|---|
| `COLABORADOR` | Qualquer pessoa da empresa |
| `GESTOR` | Colaborador que tem equipe direta. Faz tudo o que o colaborador faz, mais "Meu time" |
| `RH` | Administra a plataforma (pessoas, estrutura, trilhas, notícias, sugestões). Também é colaborador |

### Erros
Todo erro tem o mesmo formato:
```json
{
  "code": "VALIDATION_ERROR",
  "message": "Verifique os campos informados.",
  "fields": { "email": "Digite um e-mail válido" }
}
```
`fields` só aparece em erros de validação. As chaves de `fields` são os nomes dos campos do corpo da requisição, e cada valor é a mensagem que o app mostra embaixo do campo.

| `code` | HTTP | Quando |
|---|---|---|
| `VALIDATION_ERROR` | 422 | Campo vazio, formato inválido, valor fora do limite ou regra de negócio que depende dos dados enviados |
| `INVALID_CREDENTIALS` | 401 | E-mail ou senha incorretos no login. Também vale para **usuário inativo**, com a mesma mensagem, para não revelar quem existe |
| `UNAUTHORIZED` | 401 | Token ausente, inválido ou expirado |
| `FORBIDDEN` | 403 | O perfil não pode usar a rota ou ver o recurso |
| `NOT_FOUND` | 404 | O recurso não existe (ou está inativo, para quem não é RH) |
| `EMAIL_ALREADY_EXISTS` | 409 | O e-mail já pertence a outra pessoa (RN01) |
| `HIERARCHY_CYCLE` | 409 | O gestor escolhido criaria um ciclo na hierarquia (RN04) |
| `MOOD_ALREADY_REGISTERED` | 409 | A pessoa já registrou o humor hoje (RN30) |
| `ALREADY_ENROLLED` | 409 | A pessoa já está inscrita na trilha ou já a recebeu atribuída |
| `MODULES_PENDING` | 409 | Tentativa de quiz antes de ver todos os módulos do curso |

Mensagens padrão:
| `code` | `message` |
|---|---|
| `UNAUTHORIZED` | "Sessão expirada. Entre novamente." |
| `FORBIDDEN` | "Você não tem permissão para esta ação." |
| `NOT_FOUND` | "Não encontrado." |
| `VALIDATION_ERROR` | "Verifique os campos informados." (ou a mensagem da regra, quando não há campo) |

### Validações comuns
| Campo | Regra | Mensagem |
|---|---|---|
| E-mail | Formato válido, até 150 caracteres, guardado em minúsculas | "Digite um e-mail válido" |
| Senha (cadastro e troca) | Mínimo de 8 caracteres, máximo de 72 (limite do bcrypt) | "A senha precisa ter pelo menos 8 caracteres" |
| Nome de pessoa | 3 a 150 caracteres | "Digite o nome completo" |
| Nome de unidade, cargo ou time | 2 a 100 caracteres | "Digite entre 2 e 100 caracteres" |
| Título (curso, trilha, módulo, notícia, cultura) | 2 a 150 caracteres | "Digite entre 2 e 150 caracteres" |
| Datas | Formato `AAAA-MM-DD` | "Data inválida" |

Senhas são guardadas com bcrypt (RNF10).

### Enums
| Enum | Valores |
|---|---|
| Perfil (`role`) | `COLABORADOR`, `GESTOR`, `RH` |
| Status de trilha ou curso (`status`) | `NOT_STARTED`, `IN_PROGRESS`, `COMPLETED`, `OVERDUE` |
| Tipo de módulo (`type`) | `TEXT`, `LINK`, `VIDEO` |
| Origem da atribuição (`origin`) | `AUTO` (onboarding no cadastro), `RH` (atribuída pelo RH), `SELF` (a pessoa se inscreveu) |
| Item de cultura (`kind`) | `VALUE`, `POLICY` |
| Humor (`value`) | Inteiro de 1 (😞) a 5 (😄) |
| Status de sugestão (`status`) | `OPEN`, `ANSWERED` |

`OVERDUE` só existe para trilha **obrigatória** com `dueDate` no passado e ainda não concluída (RN37). Trilha da origem `SELF` nunca fica atrasada (RN42).

---

## Todas as rotas

| Rota | Arquivo | Tela | Prioridade |
|---|---|---|---|
| `POST /auth/login` | auth.md | T01 Login | P1 |
| `GET /auth/me` | auth.md | Todas (ao reabrir o app) | P1 |
| `GET /home` | home.md | T02 Página inicial | P1 |
| `GET /org-chart` | pessoas.md | T03 Organograma | P1 |
| `GET /people/{id}` | pessoas.md | T04 Perfil | P1 |
| `PUT /people/{id}/responsibilities` | pessoas.md | T04 Perfil | P1 |
| `GET /people` | pessoas.md | T08 Colaboradores | P1 |
| `POST /people` | pessoas.md | T08 Colaboradores | P1 |
| `PUT /people/{id}` | pessoas.md | T08 Colaboradores | P1 |
| `PATCH /people/{id}/status` | pessoas.md | T08 Colaboradores | P1 |
| `GET /units` | pessoas.md | T08 Colaboradores | P1 |
| `GET /positions` | pessoas.md | T08 Colaboradores | P1 |
| `GET /teams` | pessoas.md | T08, T09, T11 | P1 |
| `GET /paths` | trilhas.md | T05 Catálogo | P1 |
| `GET /paths/{id}` | trilhas.md | T06 Trilha e curso | P1 |
| `POST /paths/{id}/enroll` | trilhas.md | T05 Catálogo | P1 |
| `GET /courses/{id}` | trilhas.md | T06 Trilha e curso | P1 |
| `POST /modules/{id}/complete` | trilhas.md | T06 Trilha e curso | P1 |
| `GET /courses/{id}/quiz` | trilhas.md | T06 Curso e quiz | P1 |
| `POST /courses/{id}/quiz/attempts` | trilhas.md | T06 Curso e quiz | P1 |
| `POST /assignments` | trilhas.md | T09 Conclusão (Atribuir trilha) | P1 |
| `GET /team/progress` | trilhas.md | T07 Meu time | P1 |
| `GET /reports/completion` | trilhas.md | T09 Conclusão | P1 |
| `POST /moods` | comunicacao.md | T02 Página inicial e T12 Pesquisas e feedback | P2 |
| `GET /team/mood` | comunicacao.md | T07 Meu time | P2 |
| `GET /culture` | comunicacao.md | T10 Cultura e onboarding | P2 |
| `GET /news` · `POST /news` | comunicacao.md | T11 Notícias | P2 |
| `POST /suggestions` | comunicacao.md | T12 Pesquisas e feedback | P2 |
| `GET /suggestions/protocol/{code}` | comunicacao.md | T12 Pesquisas e feedback | P2 |
| `GET /suggestions` | comunicacao.md | T12 Pesquisas e feedback (aba Recebidas) | P2 |
| `POST /suggestions/{id}/reply` | comunicacao.md | T12 Pesquisas e feedback (aba Recebidas) | P2 |


### Núcleo e extras

Com o prazo curto, o back-end implementa primeiro o **núcleo** (o que a demonstração usa) e só depois os **extras**, na manhã de 11/12, se o núcleo estiver testado.

- **Extras:** `PUT /people/{id}/responsibilities` (P2), `GET /team/mood` e `GET /culture`.
- **Voltaram para o núcleo em 09/12 à noite** (cobrem requisitos P1 e o anonimato): `GET /people/{id}`, `PUT /people/{id}`, `POST /paths/{id}/enroll` e `GET /suggestions/protocol/{code}`.
- **`GET /home` no núcleo:** preenche só `greeting`, `moodToday`, `onboarding`, `currentPath` e `latestNews`. Os outros campos voltam com o valor de vazio da tabela em [home.md](home.md) (`[]` ou `null`), e o app não mostra esses cartões.
- Todas as outras rotas da tabela acima são núcleo.

### Fora do MVP (não implementar)
Para caber no prazo, estas rotas saíram do escopo junto com as telas que as usavam. Os dados correspondentes vêm do `V2__dados_exemplo.sql`:
- `PUT /auth/password` (troca da própria senha): quem esquece a senha fala com o RH, que define outra em `PUT /people/{id}`.
- `POST /units`, `POST /positions`, `POST /teams`: a estrutura da empresa vem dos dados de exemplo.
- `GET /courses`, `POST /courses`, `POST /paths`: cursos e trilhas vêm dos dados de exemplo.
- `POST /culture`: valores e políticas vêm dos dados de exemplo.
- `GET /people/me/career`: a tela de carreira saiu do projeto.

---

## Dados de exemplo usados nos contratos

Os exemplos usam sempre os mesmos IDs, que também são os do arquivo de dados de exemplo do banco.

| id | Pessoa | Perfil | Cargo | Time | Gestor direto |
|---|---|---|---|---|---|
| 1 | Ana Souza | COLABORADOR | Dev Júnior | Produto | Bruno Lima (2) |
| 2 | Bruno Lima | GESTOR | Tech Lead | Produto | Marcos Prado (6) |
| 3 | Carla Mendes | RH | Analista de RH | Pessoas | Marcos Prado (6) |
| 4 | Diego Rocha | COLABORADOR | Dev Pleno | Produto | Bruno Lima (2) |
| 5 | Rafael Costa | COLABORADOR | QA | Produto | Bruno Lima (2) |
| 6 | Marcos Prado | GESTOR | Diretor | Diretoria | — |
| 7 | Paula Reis | COLABORADOR | Advogada | Jurídico | Marcos Prado (6) |
| 8 | Lucas Neri | COLABORADOR (inativo) | Vendedor | Comercial | Marcos Prado (6) |
| 9 | Júlia Alves | COLABORADOR | Designer | Produto | Bruno Lima (2) |

A Júlia (9) não está nos dados de exemplo: a Carla a cadastra ao vivo na demonstração, e ela recebe o próximo id. Nos exemplos em que ela aparece, ela já foi cadastrada.

O Diego (4) é o padrinho da Ana. Todas as senhas de exemplo são `Senha@123`.

| Tabela | IDs |
|---|---|
| Unidades | 1 Blumenau |
| Cargos | 1 Dev Júnior (próximo: 2) · 2 Dev Pleno (próximo: 3) · 3 Tech Lead · 4 Analista de RH · 5 Designer · 6 QA · 7 Diretor · 8 Advogada · 9 Vendedor |
| Times | 1 Produto · 2 Pessoas · 3 Jurídico · 4 Comercial · 5 Diretoria |

| id | Trilha | Tipo |
|---|---|---|
| 1 | Primeiros passos | Onboarding, obrigatória |
| 2 | Segurança da informação | Obrigatória (atrasada para o Diego) |
| 3 | Comunicação | Aberta para inscrição |
| 4 | Liderança 1 | Aberta para inscrição |

| id | Curso | Trilha | Módulos |
|---|---|---|---|
| 1 | Conheça a Premiersoft | 1 | 1, 2, 3 |
| 2 | Código de conduta | 1 | 4, 5 |
| 3 | Segurança da informação no dia a dia | 2 | 6, 7 |
| 4 | Comunicação no trabalho | 3 | 11 Por que ouvir · 12 Perguntas abertas · 13 Escuta ativa |
| 5 | Feedback que ajuda | 4 | 14, 15 |
