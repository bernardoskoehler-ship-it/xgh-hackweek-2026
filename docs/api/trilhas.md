# Trilhas, cursos, quiz e progresso

Endereço: `http://localhost:8080/api/v1` · Convenções e erros: [README.md](README.md) · Telas: T05, T06, T07, T08, T11, T12, T16

Todas as rotas exigem `Authorization: Bearer $TOKEN`. Sem token ou com token vencido: `401 UNAUTHORIZED`. Perfil sem permissão: `403 FORBIDDEN` (formato no README).

## Como as peças se encaixam

- Um **curso** tem **módulos** em ordem (texto, link ou vídeo incorporado) e um **quiz** com nota mínima (RF29).
- Uma **trilha** é uma sequência de cursos (RF31).
- Uma **atribuição** liga uma pessoa a uma trilha: obrigatória com prazo (RH ou onboarding automático) ou livre, quando a pessoa se inscreve (RF32 a RF34, RN42).
- **Curso concluído** = todos os módulos vistos **e** nota mínima no quiz (RN33). A API grava a conclusão em `course_completions`. **Trilha concluída** = todos os cursos concluídos.

**Como o status é calculado** (nunca é gravado; a API calcula a cada leitura):
| Status | Regra |
|---|---|
| `COMPLETED` | Todos os cursos da trilha concluídos |
| `OVERDUE` | Obrigatória, `dueDate` antes de hoje e não concluída (RN37) |
| `IN_PROGRESS` | Pelo menos um módulo visto, e não concluída |
| `NOT_STARTED` | Nada feito ainda |

**Como o progresso é calculado:** `progressPercent` da trilha = itens concluídos ÷ total de itens, arredondado, contando cada módulo e cada quiz como um item. Exemplo: 3 cursos com 2 módulos e 1 quiz cada = 9 itens.

**Labels de prazo:** "Até 31/12", "Atrasado 2 dias", "Concluído", "Sem prazo" (inscrição livre).

---

## 1. Catálogo: `GET /paths`

**Quem pode:** todos. Tela T05.

**Request**
```bash
curl -X GET "http://localhost:8080/api/v1/paths" -H "Authorization: Bearer $TOKEN"
```

**200 OK** (Ana)
```json
{
  "mine": [
    {
      "id": 1,
      "title": "Primeiros passos",
      "description": "Tudo o que você precisa saber nas primeiras semanas.",
      "courseCount": 2,
      "mandatory": true,
      "origin": "AUTO",
      "dueDate": "2026-12-31",
      "status": "IN_PROGRESS",
      "progressPercent": 60,
      "label": "Até 31/12"
    },
    {
      "id": 3,
      "title": "Comunicação",
      "description": "Escuta ativa, perguntas abertas e conversas difíceis.",
      "courseCount": 1,
      "mandatory": false,
      "origin": "SELF",
      "dueDate": null,
      "status": "IN_PROGRESS",
      "progressPercent": 40,
      "label": "Sem prazo"
    }
  ],
  "open": [
    {
      "id": 4,
      "title": "Liderança 1",
      "description": "Primeiros passos para quem quer liderar.",
      "courseCount": 1
    }
  ]
}
```
- `mine`: trilhas atribuídas à pessoa ou em que ela se inscreveu. Ordem: obrigatórias primeiro (pelo prazo), depois as livres.
- `open`: trilhas com `open = true` que **não** estão em `mine`. Cada uma tem o botão "Inscrever-se".

---

## 2. Detalhe da trilha: `GET /paths/{id}`

**Quem pode:** quem tem a trilha em `mine`, qualquer pessoa se a trilha for aberta, e o RH. Tela T06.

**Request**
```bash
curl -X GET "http://localhost:8080/api/v1/paths/1" -H "Authorization: Bearer $TOKEN"
```

**200 OK**
```json
{
  "id": 1,
  "title": "Primeiros passos",
  "description": "Tudo o que você precisa saber nas primeiras semanas.",
  "onboarding": true,
  "open": false,
  "assignment": {
    "mandatory": true,
    "origin": "AUTO",
    "dueDate": "2026-12-31",
    "status": "IN_PROGRESS",
    "progressPercent": 60,
    "label": "Até 31/12"
  },
  "courses": [
    { "id": 1, "title": "Conheça a Premiersoft", "position": 1, "moduleCount": 3, "completedModules": 3, "quizPassed": true,  "status": "COMPLETED" },
    { "id": 2, "title": "Código de conduta",     "position": 2, "moduleCount": 2, "completedModules": 0, "quizPassed": false, "status": "NOT_STARTED" }
  ]
}
```
- `assignment` é `null` quando a pessoa ainda não tem a trilha (ex.: abrindo uma trilha aberta pelo catálogo). Nesse caso o app mostra o botão "Inscrever-se".
- Os cursos não são bloqueados por ordem: a pessoa pode abrir qualquer um.
- O status do curso usa as mesmas regras da trilha, sem `OVERDUE`.

**403 Forbidden** (trilha fechada que a pessoa não tem)
```json
{ "code": "FORBIDDEN", "message": "Esta trilha não está disponível para você." }
```
**404 Not Found**
```json
{ "code": "NOT_FOUND", "message": "Trilha não encontrada." }
```

---

## 3. Inscrever-se: `POST /paths/{id}/enroll`

**Quem pode:** todos, só em trilhas abertas (RF34). Tela T05 e T06.

Cria uma atribuição livre: não obrigatória, sem prazo e sem cobrança (RN42).

**Request**
```bash
curl -X POST "http://localhost:8080/api/v1/paths/4/enroll" -H "Authorization: Bearer $TOKEN"
```
Sem corpo.

**201 Created**
```json
{
  "pathId": 4,
  "title": "Liderança 1",
  "mandatory": false,
  "origin": "SELF",
  "dueDate": null,
  "status": "NOT_STARTED",
  "progressPercent": 0,
  "label": "Sem prazo"
}
```

**409 Conflict** (a pessoa já tem a trilha, inscrita ou atribuída)
```json
{ "code": "ALREADY_ENROLLED", "message": "Você já está nesta trilha." }
```
**403 Forbidden** (trilha não é aberta)
```json
{ "code": "FORBIDDEN", "message": "Esta trilha não está aberta para inscrição." }
```
**404 Not Found** (trilha não existe)

---

## 4. Curso: `GET /courses/{id}`

**Quem pode:** quem tem (em `mine`) alguma trilha que contém o curso, e o RH. Tela T06.

**Request**
```bash
curl -X GET "http://localhost:8080/api/v1/courses/4" -H "Authorization: Bearer $TOKEN"
```

**200 OK**
```json
{
  "id": 4,
  "title": "Comunicação no trabalho",
  "description": "Como ouvir e perguntar melhor no dia a dia.",
  "minScore": 70,
  "status": "IN_PROGRESS",
  "modules": [
    { "id": 11, "position": 1, "type": "TEXT",  "title": "Por que ouvir",      "content": "Ouvir bem evita retrabalho...",                 "completed": true },
    { "id": 12, "position": 2, "type": "LINK",  "title": "Perguntas abertas",  "content": "https://exemplo.com/artigo-perguntas-abertas", "completed": true },
    { "id": 13, "position": 3, "type": "VIDEO", "title": "Escuta ativa",       "content": "https://www.youtube.com/embed/xxxxxxxxxxx",    "completed": false }
  ],
  "quiz": {
    "questionCount": 4,
    "available": false,
    "bestScore": null,
    "passed": false
  }
}
```
**Como o app mostra cada tipo de módulo**
| `type` | `content` | Na tela |
|---|---|---|
| `TEXT` | Texto simples (parágrafos separados por linha em branco) | Texto na área de conteúdo |
| `LINK` | URL | Botão "Abrir link" que abre em nova aba |
| `VIDEO` | URL de incorporação (`/embed/` do YouTube) | Vídeo incorporado (no Flutter web, `HtmlElementView` com iframe) |

- `quiz.available` só fica `true` quando todos os módulos foram vistos.
- `bestScore` é a maior nota da pessoa nesse quiz, ou `null` se nunca tentou. Só a própria pessoa recebe esse campo; o RH recebe `null`.

**403 Forbidden** (a pessoa não tem trilha com este curso)
```json
{ "code": "FORBIDDEN", "message": "Este curso não está disponível para você." }
```
**404 Not Found**
```json
{ "code": "NOT_FOUND", "message": "Curso não encontrado." }
```

---

## 5. Marcar módulo como visto: `POST /modules/{id}/complete`

**Quem pode:** quem pode ver o curso do módulo. Tela T06, botão "Marcar como visto e continuar".

Pode ser chamada de novo sem erro: se o módulo já estava visto, nada muda e a resposta é a mesma.

**Request**
```bash
curl -X POST "http://localhost:8080/api/v1/modules/13/complete" -H "Authorization: Bearer $TOKEN"
```
Sem corpo.

**200 OK**
```json
{
  "moduleId": 13,
  "completed": true,
  "courseId": 4,
  "completedModules": 3,
  "moduleCount": 3,
  "quizAvailable": true,
  "nextModuleId": null
}
```
- `nextModuleId`: o próximo módulo não visto do curso, ou `null`. Quando é `null` e `quizAvailable` é `true`, o app mostra o botão "Fazer o quiz".
- Marcar módulo nunca conclui o curso sozinho: falta o quiz.

**403 Forbidden** e **404 Not Found**: iguais ao curso.

---

## 6. Perguntas do quiz: `GET /courses/{id}/quiz`

**Quem pode:** quem pode ver o curso. Tela T07.

**Request**
```bash
curl -X GET "http://localhost:8080/api/v1/courses/4/quiz" -H "Authorization: Bearer $TOKEN"
```

**200 OK** (a resposta certa **não** vem)
```json
{
  "courseId": 4,
  "title": "Comunicação no trabalho",
  "minScore": 70,
  "available": true,
  "questions": [
    {
      "id": 21,
      "statement": "O que é escuta ativa?",
      "options": [
        "Ouvir enquanto prepara a resposta",
        "Ouvir com atenção e confirmar o que entendeu",
        "Anotar tudo o que a pessoa fala"
      ]
    },
    {
      "id": 22,
      "statement": "Qual destas é uma pergunta aberta?",
      "options": [
        "Você terminou a tarefa?",
        "Como foi a reunião com o cliente?",
        "A entrega é amanhã?"
      ]
    }
  ]
}
```
- `available: false` quando faltam módulos. O app mostra "Conclua todos os módulos para liberar o quiz" e não deixa enviar.
- A posição de cada opção (0, 1, 2...) é o `optionIndex` usado no envio.

**403** e **404**: iguais ao curso.

---

## 7. Enviar respostas: `POST /courses/{id}/quiz/attempts`

**Quem pode:** quem pode ver o curso. Tela T07, botão "Enviar".

Tentativas ilimitadas. A API guarda cada tentativa em `quiz_attempts` e vale a melhor nota. O quiz só libera com todos os módulos vistos.

**Request**
```bash
curl -X POST "http://localhost:8080/api/v1/courses/4/quiz/attempts" \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "answers": [
      { "questionId": 21, "optionIndex": 1 },
      { "questionId": 22, "optionIndex": 1 },
      { "questionId": 23, "optionIndex": 0 },
      { "questionId": 24, "optionIndex": 2 }
    ]
  }'
```

**Corpo**
| Campo | Tipo | Regra |
|---|---|---|
| `answers` | lista | Uma resposta para **cada** pergunta do quiz, sem repetir |
| `answers[].questionId` | número | Pergunta deste quiz |
| `answers[].optionIndex` | número | Entre 0 e o número de opções − 1 |

**201 Created** (aprovada)
```json
{
  "attemptId": 31,
  "score": 75,
  "minScore": 70,
  "passed": true,
  "courseCompleted": true,
  "pathId": 3,
  "pathProgressPercent": 100,
  "pathCompleted": true
}
```
- `score` = acertos ÷ perguntas × 100, arredondado para inteiro.
- `courseCompleted` é `true` quando a nota alcança `minScore` e todos os módulos estão vistos (RN33).
- `pathId`, `pathProgressPercent` e `pathCompleted` se referem à trilha da pessoa que contém o curso (a obrigatória primeiro, se houver mais de uma).
- A resposta **não** diz quais questões estavam certas, para o quiz continuar valendo nas próximas tentativas.

**201 Created** (reprovada): mesmo formato, com `"passed": false` e `"courseCompleted": false`. O app mostra "Você fez 50. A nota mínima é 70." e o botão "Tentar de novo".

**409 Conflict** (faltam módulos)
```json
{ "code": "MODULES_PENDING", "message": "Conclua todos os módulos antes do quiz." }
```

**422 Unprocessable Entity** (respostas incompletas ou inválidas)
```json
{
  "code": "VALIDATION_ERROR",
  "message": "Verifique os campos informados.",
  "fields": { "answers": "Responda todas as perguntas" }
}
```

**403** e **404**: iguais ao curso.

---

## 8. Criar curso: `POST /courses`

**Quem pode:** RH (RF29). Tela T11, aba "Cursos".

Cria o curso, os módulos e as perguntas de uma vez. No MVP não há edição de curso.

**Request**
```bash
curl -X POST "http://localhost:8080/api/v1/courses" \
  -H "Authorization: Bearer $TOKEN_CARLA" \
  -H "Content-Type: application/json" \
  -d '{
    "title": "LGPD no dia a dia",
    "description": "O básico de proteção de dados para todos.",
    "minScore": 70,
    "modules": [
      { "type": "TEXT",  "title": "O que é dado pessoal", "content": "Dado pessoal é qualquer informação..." },
      { "type": "VIDEO", "title": "Casos reais",          "content": "https://www.youtube.com/embed/xxxxxxxxxxx" }
    ],
    "questions": [
      {
        "statement": "CPF é um dado pessoal?",
        "options": ["Sim", "Não"],
        "correctOption": 0
      }
    ]
  }'
```

**Corpo**
| Campo | Tipo | Regra |
|---|---|---|
| `title` | texto | Obrigatório, 2 a 150 caracteres |
| `description` | texto | Opcional, até 1000 caracteres |
| `minScore` | número | Obrigatório, de 0 a 100 |
| `modules` | lista | Pelo menos 1. A ordem da lista é a ordem dos módulos |
| `modules[].type` | enum | `TEXT`, `LINK` ou `VIDEO` |
| `modules[].title` | texto | Obrigatório, 2 a 150 caracteres |
| `modules[].content` | texto | Obrigatório. Para `LINK` e `VIDEO`, uma URL `https://` |
| `questions` | lista | Pelo menos 1 |
| `questions[].statement` | texto | Obrigatório, até 500 caracteres |
| `questions[].options` | lista de textos | De 2 a 5 opções |
| `questions[].correctOption` | número | Índice de uma das opções |

**201 Created**
```json
{
  "id": 6,
  "title": "LGPD no dia a dia",
  "description": "O básico de proteção de dados para todos.",
  "minScore": 70,
  "moduleCount": 2,
  "questionCount": 1
}
```

**422 Unprocessable Entity**
```json
{
  "code": "VALIDATION_ERROR",
  "message": "Verifique os campos informados.",
  "fields": {
    "modules": "Adicione pelo menos um módulo",
    "questions[0].options": "Cada pergunta precisa de 2 a 5 opções"
  }
}
```
As chaves de `fields` usam o caminho do campo na lista (`modules[1].content`, `questions[0].correctOption`).

**403 Forbidden** (quem pede não é RH)

**Lista de cursos para montar trilhas:** a T11 precisa listar os cursos existentes. Use `GET /courses`, que só o RH chama:
```bash
curl -X GET "http://localhost:8080/api/v1/courses" -H "Authorization: Bearer $TOKEN_CARLA"
```
```json
[
  { "id": 1, "title": "Conheça a Premiersoft", "moduleCount": 3, "questionCount": 3 },
  { "id": 2, "title": "Código de conduta",     "moduleCount": 2, "questionCount": 2 }
]
```

---

## 9. Montar trilha: `POST /paths`

**Quem pode:** RH (RF31). Tela T11, aba "Trilhas".

**Request**
```bash
curl -X POST "http://localhost:8080/api/v1/paths" \
  -H "Authorization: Bearer $TOKEN_CARLA" \
  -H "Content-Type: application/json" \
  -d '{
    "title": "Proteção de dados",
    "description": "Trilha obrigatória para toda a empresa.",
    "open": false,
    "onboarding": false,
    "dueDays": null,
    "courseIds": [6, 3]
  }'
```

**Corpo**
| Campo | Tipo | Regra |
|---|---|---|
| `title` | texto | Obrigatório, 2 a 150 caracteres |
| `description` | texto | Opcional, até 1000 caracteres |
| `open` | booleano | `true` aparece no catálogo para inscrição livre |
| `onboarding` | booleano | `true` vira a trilha atribuída no cadastro. Só pode existir uma |
| `dueDays` | número ou `null` | Prazo padrão em dias. Obrigatório (de 1 a 365) quando `onboarding` é `true`: o prazo do onboarding é a admissão + `dueDays` |
| `courseIds` | lista de números | Pelo menos 1 curso existente, sem repetir. A ordem da lista é a ordem da trilha |

**201 Created**
```json
{
  "id": 5,
  "title": "Proteção de dados",
  "description": "Trilha obrigatória para toda a empresa.",
  "open": false,
  "onboarding": false,
  "dueDays": null,
  "courses": [
    { "id": 6, "title": "LGPD no dia a dia", "position": 1 },
    { "id": 3, "title": "Segurança da informação no dia a dia", "position": 2 }
  ]
}
```

**422 Unprocessable Entity**
```json
{
  "code": "VALIDATION_ERROR",
  "message": "Verifique os campos informados.",
  "fields": { "onboarding": "Já existe uma trilha de onboarding" }
}
```
Outros casos: `"courseIds": "Escolha pelo menos um curso"`, `"courseIds": "Curso não encontrado"`.

**403 Forbidden** (quem pede não é RH)

**Lista de trilhas para atribuir:** na T11 o RH usa `GET /paths`; para o perfil RH, a resposta traz também a lista `all` com todas as trilhas:
```json
"all": [
  { "id": 1, "title": "Primeiros passos", "courseCount": 2, "open": false, "onboarding": true },
  { "id": 2, "title": "Segurança da informação", "courseCount": 1, "open": false, "onboarding": false }
]
```
Para os outros perfis, `all` não vem.

---

## 10. Atribuir trilha: `POST /assignments`

**Quem pode:** RH (RF32). Tela T11, aba "Atribuir".

Atribui uma trilha **sempre obrigatória**, com prazo, a **uma pessoa** (`userId`) **ou** a **um time inteiro** (`teamId`: as pessoas ativas do time no momento da atribuição). Quem já tem a trilha, atribuída ou inscrita por conta própria, é ignorado e nada muda para essa pessoa.

**Request** (para uma pessoa)
```bash
curl -X POST "http://localhost:8080/api/v1/assignments" \
  -H "Authorization: Bearer $TOKEN_CARLA" \
  -H "Content-Type: application/json" \
  -d '{
    "pathId": 2,
    "userId": 1,
    "teamId": null,
    "dueDate": "2026-12-20"
  }'
```

**Request** (para um time)
```json
{ "pathId": 2, "userId": null, "teamId": 1, "dueDate": "2026-12-20" }
```

**Corpo**
| Campo | Tipo | Regra |
|---|---|---|
| `pathId` | número | Obrigatório, trilha existente |
| `userId` | número ou `null` | Pessoa ativa. Preencha **ou** `userId` **ou** `teamId`, nunca os dois |
| `teamId` | número ou `null` | Time existente |
| `dueDate` | data | Obrigatória, hoje ou depois |

**201 Created** (time Produto: 5 pessoas, o Diego já tinha a trilha)
```json
{ "assigned": 4, "skipped": 1 }
```
- `assigned`: pessoas que receberam a trilha (`mandatory = true`, origem `RH`).
- `skipped`: pessoas ignoradas porque já tinham a trilha.
- Para uma pessoa só: `{ "assigned": 1, "skipped": 0 }` ou `{ "assigned": 0, "skipped": 1 }`. O app mostra "Essa pessoa já tem esta trilha" no segundo caso.

**422 Unprocessable Entity**
```json
{
  "code": "VALIDATION_ERROR",
  "message": "Verifique os campos informados.",
  "fields": { "userId": "Escolha uma pessoa ou um time", "dueDate": "O prazo não pode estar no passado" }
}
```

**403 Forbidden** (quem pede não é RH) · **404 Not Found** (trilha, pessoa ou time não existe)

---

## 11. Progresso do time: `GET /team/progress`

**Quem pode:** quem tem equipe direta ativa: perfil `GESTOR` (RF39). Para quem não tem equipe, `403`. Tela T08.

Mostra só os **subordinados diretos**, só as trilhas e o progresso, **sem as notas** dos quizzes (RN18).

**Request**
```bash
curl -X GET "http://localhost:8080/api/v1/team/progress" -H "Authorization: Bearer $TOKEN_BRUNO"
```

**200 OK**
```json
{
  "teamName": "Produto",
  "members": [
    {
      "userId": 1,
      "name": "Ana Souza",
      "position": "Dev Júnior",
      "paths": [
        { "pathId": 1, "title": "Primeiros passos", "mandatory": true,  "dueDate": "2026-12-31", "status": "IN_PROGRESS", "progressPercent": 60,  "label": "Até 31/12" },
        { "pathId": 3, "title": "Comunicação",      "mandatory": false, "dueDate": null,         "status": "IN_PROGRESS", "progressPercent": 40,  "label": "Sem prazo" }
      ]
    },
    {
      "userId": 4,
      "name": "Diego Rocha",
      "position": "Dev Pleno",
      "paths": [
        { "pathId": 2, "title": "Segurança da informação", "mandatory": true, "dueDate": "2026-12-07", "status": "OVERDUE", "progressPercent": 30, "label": "Atrasado 2 dias" }
      ]
    },
    {
      "userId": 5,
      "name": "Rafael Costa",
      "position": "QA",
      "paths": [
        { "pathId": 3, "title": "Comunicação", "mandatory": false, "dueDate": null, "status": "COMPLETED", "progressPercent": 100, "label": "Concluído" }
      ]
    },
    {
      "userId": 9,
      "name": "Júlia Alves",
      "position": "Designer",
      "paths": [
        { "pathId": 1, "title": "Primeiros passos", "mandatory": true, "dueDate": "2027-01-08", "status": "NOT_STARTED", "progressPercent": 0, "label": "Até 08/01" }
      ]
    }
  ]
}
```
- `teamName`: primeiro time do gestor, só para o título da tela.
- `members` em ordem alfabética; dentro de cada pessoa, atrasadas primeiro.
- O cartão "Atenção" da T08 é montado no app, filtrando `status = OVERDUE`.

**403 Forbidden** (quem pede não tem equipe direta)
```json
{ "code": "FORBIDDEN", "message": "Você não tem uma equipe para acompanhar." }
```

---

## 12. Relatório de conclusão: `GET /reports/completion`

**Quem pode:** RH (RF40). Tela T12.

Mostra **só o status** de cada atribuição, sem progresso detalhado e sem notas (RN20).

**Parâmetros (opcionais)**
| Parâmetro | Exemplo | Efeito |
|---|---|---|
| `teamId` | `teamId=1` | Só pessoas desse time |

**Request**
```bash
curl -X GET "http://localhost:8080/api/v1/reports/completion?teamId=1" -H "Authorization: Bearer $TOKEN_CARLA"
```

**200 OK**
```json
{
  "summary": {
    "completionPercent": 20,
    "completedCount": 1,
    "inProgressCount": 2,
    "notStartedCount": 1,
    "overdueCount": 1
  },
  "rows": [
    { "userId": 1, "name": "Ana Souza",    "team": "Produto", "pathId": 1, "pathTitle": "Primeiros passos",        "mandatory": true,  "dueDate": "2026-12-31", "status": "IN_PROGRESS", "label": "Até 31/12" },
    { "userId": 1, "name": "Ana Souza",    "team": "Produto", "pathId": 3, "pathTitle": "Comunicação",             "mandatory": false, "dueDate": null,         "status": "IN_PROGRESS", "label": "Sem prazo" },
    { "userId": 4, "name": "Diego Rocha",  "team": "Produto", "pathId": 2, "pathTitle": "Segurança da informação", "mandatory": true,  "dueDate": "2026-12-07", "status": "OVERDUE",     "label": "Atrasado 2 dias" },
    { "userId": 5, "name": "Rafael Costa", "team": "Produto", "pathId": 3, "pathTitle": "Comunicação",             "mandatory": false, "dueDate": null,         "status": "COMPLETED",   "label": "Concluído" },
    { "userId": 9, "name": "Júlia Alves",  "team": "Produto", "pathId": 1, "pathTitle": "Primeiros passos",        "mandatory": true,  "dueDate": "2027-01-08", "status": "NOT_STARTED", "label": "Até 08/01" }
  ]
}
```
- Só pessoas ativas. Ordem: atrasadas primeiro, depois por nome.
- `summary` conta todas as linhas filtradas; `completionPercent` = concluídas ÷ total, arredondado.

**403 Forbidden** (quem pede não é RH) · **404 Not Found** (`teamId` não existe)

---

## 13. Carreira: `GET /people/me/career` (P3, se der tempo)

**Quem pode:** todos, sempre da própria pessoa (RF13, RF14). Tela T16.

Usa o `next_position_id` do cargo atual e as trilhas exigidas para o próximo cargo (tabela `position_paths`: `position_id`, `path_id`).

**Request**
```bash
curl -X GET "http://localhost:8080/api/v1/people/me/career" -H "Authorization: Bearer $TOKEN"
```

**200 OK**
```json
{
  "currentPosition": { "id": 1, "name": "Dev Júnior" },
  "nextPosition": { "id": 2, "name": "Dev Pleno" },
  "requiredPaths": [
    { "id": 3, "title": "Comunicação",             "status": "IN_PROGRESS", "completed": false },
    { "id": 2, "title": "Segurança da informação", "status": null,          "completed": false }
  ],
  "completedCount": 0,
  "requiredCount": 2
}
```
- `status` é `null` quando a pessoa ainda não tem a trilha. O app mostra o botão "Ver trilha".
- Se o cargo atual não tem próximo cargo, `nextPosition` vem `null` e `requiredPaths` vem `[]`. O app mostra "Você está no último cargo desta carreira".
