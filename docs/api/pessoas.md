# Pessoas, organograma e estrutura

Endereço: `http://localhost:8080/api/v1` · Convenções e erros: [README.md](README.md) · Telas: T03, T04, T09, T10

Todas as rotas exigem `Authorization: Bearer $TOKEN`. Sem token ou com token vencido, todas respondem:
```json
{ "code": "UNAUTHORIZED", "message": "Sessão expirada. Entre novamente." }
```
Quando o perfil não pode usar a rota (status 403):
```json
{ "code": "FORBIDDEN", "message": "Você não tem permissão para esta ação." }
```

---

## 1. Organograma: `GET /org-chart`

**Quem pode:** todos (RF08). Tela T03.

Monta a árvore pelo gestor direto (`manager_id`) de cada pessoa. Só pessoas **ativas** aparecem. A raiz é quem não tem gestor; a resposta é uma lista porque pode haver mais de uma raiz. Os filhos vêm em ordem alfabética.

**Request**
```bash
curl -X GET "http://localhost:8080/api/v1/org-chart" \
  -H "Authorization: Bearer $TOKEN"
```

**200 OK**
```json
[
  {
    "id": 6,
    "name": "Marcos Prado",
    "position": "Diretor",
    "team": "Diretoria",
    "initials": "MP",
    "children": [
      {
        "id": 2,
        "name": "Bruno Lima",
        "position": "Tech Lead",
        "team": "Produto",
        "initials": "BL",
        "children": [
          { "id": 1, "name": "Ana Souza",    "position": "Dev Júnior", "team": "Produto", "initials": "AS", "children": [] },
          { "id": 4, "name": "Diego Rocha",  "position": "Dev Pleno",  "team": "Produto", "initials": "DR", "children": [] },
          { "id": 9, "name": "Júlia Alves",  "position": "Designer",   "team": "Produto", "initials": "JA", "children": [] },
          { "id": 5, "name": "Rafael Costa", "position": "QA",         "team": "Produto", "initials": "RC", "children": [] }
        ]
      },
      { "id": 3, "name": "Carla Mendes", "position": "Analista de RH", "team": "Pessoas",  "initials": "CM", "children": [] },
      { "id": 7, "name": "Paula Reis",   "position": "Advogada",       "team": "Jurídico", "initials": "PR", "children": [] }
    ]
  }
]
```
- `team` é o primeiro time da pessoa (menor id), ou `null`.
- Se uma pessoa ativa tem um gestor inativo, ela aparece como raiz. A regra de `PATCH /people/{id}/status` evita esse caso.
- A busca por nome da T03 é feita no app, em cima desta árvore. Não há rota de busca para todos.

---

## 2. Perfil: `GET /people/{id}`

**Quem pode:** todos (RF15, RN13). Tela T04.

**Request**
```bash
curl -X GET "http://localhost:8080/api/v1/people/2" \
  -H "Authorization: Bearer $TOKEN"
```

**200 OK** (Ana vendo o perfil do Bruno)
```json
{
  "id": 2,
  "name": "Bruno Lima",
  "email": "bruno.lima@empresa.com",
  "initials": "BL",
  "role": "GESTOR",
  "active": true,
  "position": { "id": 3, "name": "Tech Lead" },
  "unit": { "id": 1, "name": "Blumenau" },
  "teams": [ { "id": 1, "name": "Produto" } ],
  "manager": { "id": 6, "name": "Marcos Prado" },
  "admissionDate": "2023-03-01",
  "directReports": [
    { "id": 1, "name": "Ana Souza",    "position": "Dev Júnior" },
    { "id": 4, "name": "Diego Rocha",  "position": "Dev Pleno" },
    { "id": 9, "name": "Júlia Alves",  "position": "Designer" },
    { "id": 5, "name": "Rafael Costa", "position": "QA" }
  ],
  "responsibilities": [
    { "id": 1, "description": "Arquitetura do produto" },
    { "id": 2, "description": "Revisão de código do time" },
    { "id": 3, "description": "Contratação de devs" }
  ],
  "completedPaths": [
    { "id": 1, "title": "Primeiros passos", "completedAt": "2023-03-20" },
    { "id": 4, "title": "Liderança 1",      "completedAt": "2024-06-11" }
  ],
  "showEducation": true,
  "education": "Ciência da Computação, FURB (2019)",
  "canEditResponsibilities": false
}
```

**O que cada um vê**
| Campo | Quem vê |
|---|---|
| Dados corporativos (nome, e-mail, cargo, unidade, times, gestor, admissão, equipe direta, responsabilidades) | Todos (RN13) |
| `completedPaths` (selos de concluído) | Todos. Só trilhas concluídas, sem notas e sem progresso (RN17 a RN20) |
| `education` | Todos, se `showEducation = true`. Se for `false`, vem `null` para os outros; a própria pessoa e o RH sempre veem |
| `canEditResponsibilities` | `true` só quando quem pede é o **gestor direto** da pessoa (RN08) |

- `directReports` traz só pessoas ativas.
- O progresso das trilhas não aparece aqui. O gestor vê em `GET /team/progress`; o RH, em `GET /reports/completion`.

**404 Not Found** (id não existe, ou a pessoa está inativa e quem pede não é RH)
```json
{ "code": "NOT_FOUND", "message": "Pessoa não encontrada." }
```

---

## 3. Responsabilidades: `PUT /people/{id}/responsibilities`

**Quem pode:** só o **gestor direto** da pessoa (RF09, RN08). Tela T04, botão "Editar".

Troca a lista inteira: o que não vier no corpo é apagado.

**Request**
```bash
curl -X PUT "http://localhost:8080/api/v1/people/1/responsibilities" \
  -H "Authorization: Bearer $TOKEN_BRUNO" \
  -H "Content-Type: application/json" \
  -d '{
    "responsibilities": [
      "Telas do módulo de trilhas",
      "Testes do app web"
    ]
  }'
```

**Corpo**
| Campo | Tipo | Regra |
|---|---|---|
| `responsibilities` | lista de textos | Obrigatória (pode ser `[]`), no máximo 10 itens, cada item com 2 a 255 caracteres |

**200 OK**
```json
{
  "personId": 1,
  "responsibilities": [
    { "id": 7, "description": "Telas do módulo de trilhas" },
    { "id": 8, "description": "Testes do app web" }
  ]
}
```

**403 Forbidden** (quem pede não é o gestor direto; vale até para o RH)
```json
{ "code": "FORBIDDEN", "message": "Só o gestor direto pode editar as responsabilidades." }
```

**404 Not Found**
```json
{ "code": "NOT_FOUND", "message": "Pessoa não encontrada." }
```

**422 Unprocessable Entity**
```json
{
  "code": "VALIDATION_ERROR",
  "message": "Verifique os campos informados.",
  "fields": { "responsibilities": "Cada responsabilidade precisa ter entre 2 e 255 caracteres" }
}
```

---

## 4. Lista de pessoas: `GET /people`

**Quem pode:** RH (RF01). Tela T09.

**Parâmetros (opcionais)**
| Parâmetro | Exemplo | Efeito |
|---|---|---|
| `q` | `q=ana` | Filtra por nome ou e-mail, sem diferenciar maiúsculas nem acentos |
| `active` | `active=true` | `true` só ativos, `false` só inativos. Sem o parâmetro, vêm todos |

**Request**
```bash
curl -X GET "http://localhost:8080/api/v1/people?q=ro&active=true" \
  -H "Authorization: Bearer $TOKEN_CARLA"
```

**200 OK** (ordem alfabética)
```json
[
  {
    "id": 4,
    "name": "Diego Rocha",
    "email": "diego.rocha@empresa.com",
    "role": "COLABORADOR",
    "active": true,
    "position": { "id": 2, "name": "Dev Pleno" },
    "unit": { "id": 1, "name": "Blumenau" },
    "teams": [ { "id": 1, "name": "Produto" } ],
    "manager": { "id": 2, "name": "Bruno Lima" }
  }
]
```
Nenhum resultado: `[]`.

**403 Forbidden** (quem pede não é RH)

---

## 5. Cadastrar pessoa: `POST /people`

**Quem pode:** RH (RF01, RN01). Tela T09, botão "+ Nova pessoa". **É a única forma de criar uma conta no Nexus.**

Ao salvar, a API atribui sozinha a trilha de onboarding (a trilha com `onboarding = true`), obrigatória, com prazo de **`due_days` dias a partir da admissão** (30 nos dados de exemplo) e origem `AUTO` (RF33, RN32). Se ainda não existe trilha de onboarding, a pessoa é criada sem atribuição e `onboardingAssignment` vem `null`.

**Request**
```bash
curl -X POST "http://localhost:8080/api/v1/people" \
  -H "Authorization: Bearer $TOKEN_CARLA" \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Júlia Alves",
    "email": "julia.alves@empresa.com",
    "password": "Bemvinda@2026",
    "role": "COLABORADOR",
    "positionId": 5,
    "unitId": 1,
    "teamIds": [1],
    "managerId": 2,
    "buddyId": 4,
    "admissionDate": "2026-12-09",
    "birthDate": "2000-05-14"
  }'
```

**Corpo**
| Campo | Tipo | Regra |
|---|---|---|
| `name` | texto | Obrigatório, 3 a 150 caracteres |
| `email` | texto | Obrigatório, e-mail válido, único (RN01) |
| `password` | texto | Obrigatório, senha inicial de 8 a 72 caracteres. O RH repassa à pessoa |
| `role` | enum | Obrigatório: `COLABORADOR`, `GESTOR` ou `RH` |
| `positionId` | número | Obrigatório, cargo existente |
| `unitId` | número | Obrigatório, unidade existente |
| `teamIds` | lista de números | Obrigatória (pode ser `[]`), times existentes |
| `managerId` | número ou `null` | Pessoa ativa existente. No máximo um gestor (RN03) |
| `buddyId` | número ou `null` | Padrinho: pessoa ativa existente |
| `admissionDate` | data | Obrigatória |
| `birthDate` | data ou `null` | Opcional, usada nos destaques da página inicial |

**201 Created**
```json
{
  "id": 9,
  "name": "Júlia Alves",
  "email": "julia.alves@empresa.com",
  "role": "COLABORADOR",
  "active": true,
  "position": { "id": 5, "name": "Designer" },
  "unit": { "id": 1, "name": "Blumenau" },
  "teams": [ { "id": 1, "name": "Produto" } ],
  "manager": { "id": 2, "name": "Bruno Lima" },
  "buddy": { "id": 4, "name": "Diego Rocha" },
  "admissionDate": "2026-12-09",
  "birthDate": "2000-05-14",
  "onboardingAssignment": {
    "pathId": 1,
    "title": "Primeiros passos",
    "mandatory": true,
    "origin": "AUTO",
    "dueDate": "2027-01-08"
  }
}
```

**409 Conflict** (e-mail já cadastrado, ativo ou inativo)
```json
{
  "code": "EMAIL_ALREADY_EXISTS",
  "message": "Já existe uma pessoa com este e-mail.",
  "fields": { "email": "Já existe uma pessoa com este e-mail" }
}
```

**422 Unprocessable Entity**
```json
{
  "code": "VALIDATION_ERROR",
  "message": "Verifique os campos informados.",
  "fields": {
    "name": "Digite o nome completo",
    "password": "A senha precisa ter pelo menos 8 caracteres",
    "positionId": "Escolha um cargo",
    "managerId": "Gestor não encontrado ou inativo"
  }
}
```

**403 Forbidden** (quem pede não é RH)

Uma pessoa nova não tem equipe, então o cadastro nunca cria ciclo na hierarquia.

---

## 6. Editar pessoa: `PUT /people/{id}`

**Quem pode:** RH. Tela T09, painel de edição.

Mesmo corpo do cadastro, com duas diferenças:
- `password` é **opcional**. Se vier preenchida, vira a nova senha da pessoa (é assim que o RH atende quem esqueceu a senha). Se vier `null` ou não vier, a senha não muda.
- O onboarding não é atribuído de novo.

**Request**
```bash
curl -X PUT "http://localhost:8080/api/v1/people/9" \
  -H "Authorization: Bearer $TOKEN_CARLA" \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Júlia Alves",
    "email": "julia.alves@empresa.com",
    "password": null,
    "role": "COLABORADOR",
    "positionId": 5,
    "unitId": 1,
    "teamIds": [1],
    "managerId": 2,
    "buddyId": 4,
    "admissionDate": "2026-12-09",
    "birthDate": "2000-05-14"
  }'
```

**200 OK:** a pessoa atualizada, no mesmo formato do 201 do cadastro, sem `onboardingAssignment`.

**409 Conflict** (o gestor escolhido criaria um ciclo, ou é a própria pessoa; RN04)
```json
{
  "code": "HIERARCHY_CYCLE",
  "message": "Esse gestor criaria um ciclo na hierarquia.",
  "fields": { "managerId": "Marcos Prado já está abaixo desta pessoa na hierarquia" }
}
```
Exemplo: tentar colocar a Ana (1) como gestora do Bruno (2), sendo que o Bruno é gestor da Ana.

**409 Conflict** (`EMAIL_ALREADY_EXISTS`), **422** (`VALIDATION_ERROR`), **403** e **404**: iguais ao cadastro.

**Como checar o ciclo:** a partir do `managerId` escolhido, subir pela cadeia de gestores. Se chegar na própria pessoa, é ciclo. Essa regra tem teste automático (RNF27).

---

## 7. Ativar ou inativar: `PATCH /people/{id}/status`

**Quem pode:** RH. Tela T09.

A pessoa nunca é excluída (RN02). Inativa, ela perde o acesso na hora: o login responde `INVALID_CREDENTIALS`, e um token que ela já tinha passa a responder `UNAUTHORIZED` na próxima chamada. O histórico fica guardado.

**Request**
```bash
curl -X PATCH "http://localhost:8080/api/v1/people/8/status" \
  -H "Authorization: Bearer $TOKEN_CARLA" \
  -H "Content-Type: application/json" \
  -d '{ "active": false }'
```

**Corpo**
| Campo | Tipo | Regra |
|---|---|---|
| `active` | booleano | Obrigatório |

**200 OK**
```json
{ "id": 8, "active": false }
```

**422 Unprocessable Entity** (inativar a si mesmo)
```json
{ "code": "VALIDATION_ERROR", "message": "Você não pode inativar a própria conta." }
```

**422 Unprocessable Entity** (inativar quem ainda tem equipe direta ativa)
```json
{ "code": "VALIDATION_ERROR", "message": "Troque o gestor das pessoas da equipe antes de inativar." }
```

**403** e **404**: iguais às outras rotas.

---

## 8. Unidades, cargos e times

**Quem pode:** `GET` todos (alimenta os formulários e filtros); `POST` só RH (RF06). Tela T10 e os campos de escolha da T09, T11, T12 e T14.

No MVP não há edição nem exclusão dessas três listas.

### `GET /units`
```bash
curl -X GET "http://localhost:8080/api/v1/units" -H "Authorization: Bearer $TOKEN"
```
**200 OK**
```json
[ { "id": 1, "name": "Blumenau" } ]
```

### `POST /units`
```bash
curl -X POST "http://localhost:8080/api/v1/units" \
  -H "Authorization: Bearer $TOKEN_CARLA" \
  -H "Content-Type: application/json" \
  -d '{ "name": "Florianópolis" }'
```
**201 Created**
```json
{ "id": 2, "name": "Florianópolis" }
```

### `GET /positions`
**200 OK**
```json
[
  { "id": 1, "name": "Dev Júnior",     "nextPosition": { "id": 2, "name": "Dev Pleno" } },
  { "id": 2, "name": "Dev Pleno",      "nextPosition": { "id": 3, "name": "Tech Lead" } },
  { "id": 3, "name": "Tech Lead",      "nextPosition": null },
  { "id": 4, "name": "Analista de RH", "nextPosition": null }
]
```

### `POST /positions`
```bash
curl -X POST "http://localhost:8080/api/v1/positions" \
  -H "Authorization: Bearer $TOKEN_CARLA" \
  -H "Content-Type: application/json" \
  -d '{ "name": "Dev Sênior", "nextPositionId": null }'
```
| Campo | Tipo | Regra |
|---|---|---|
| `name` | texto | Obrigatório, 2 a 100 caracteres, único |
| `nextPositionId` | número ou `null` | Cargo existente, usado no caminho de carreira (T16) |

**201 Created**
```json
{ "id": 10, "name": "Dev Sênior", "nextPosition": null }
```

### `GET /teams`
**200 OK**
```json
[
  { "id": 1, "name": "Produto",   "memberCount": 5 },
  { "id": 2, "name": "Pessoas",   "memberCount": 1 },
  { "id": 3, "name": "Jurídico",  "memberCount": 1 },
  { "id": 4, "name": "Comercial", "memberCount": 0 },
  { "id": 5, "name": "Diretoria", "memberCount": 1 }
]
```
`memberCount` conta só pessoas ativas.

### `POST /teams`
```bash
curl -X POST "http://localhost:8080/api/v1/teams" \
  -H "Authorization: Bearer $TOKEN_CARLA" \
  -H "Content-Type: application/json" \
  -d '{ "name": "Marketing" }'
```
**201 Created**
```json
{ "id": 6, "name": "Marketing", "memberCount": 0 }
```
As pessoas entram no time pelo cadastro ou pela edição da pessoa (`teamIds`).

### Erros das três rotas de `POST`
**409 Conflict** (nome repetido; a comparação ignora maiúsculas e acentos)
```json
{
  "code": "NAME_ALREADY_EXISTS",
  "message": "Já existe um time com este nome.",
  "fields": { "name": "Já existe um time com este nome" }
}
```
**422 Unprocessable Entity** (nome vazio ou fora do tamanho)
```json
{
  "code": "VALIDATION_ERROR",
  "message": "Verifique os campos informados.",
  "fields": { "name": "Digite entre 2 e 100 caracteres" }
}
```
**403 Forbidden** (quem pede não é RH)
