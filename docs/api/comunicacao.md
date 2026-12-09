# Humor, cultura, notícias e sugestões

Endereço: `http://localhost:8080/api/v1` · Convenções e erros: [README.md](README.md) · Telas: T02, T08, T13, T14, T15

Todas as rotas exigem `Authorization: Bearer $TOKEN`. Sem token ou com token vencido: `401 UNAUTHORIZED`. Perfil sem permissão: `403 FORBIDDEN` (formato no README).

---

## 1. Registrar o humor do dia: `POST /moods`

**Quem pode:** todos (RF25). Tela T02, cartão "Como você está hoje?".

Um registro por pessoa por dia (RN30). O dia é a data atual no fuso `America/Sao_Paulo`.

**Request**
```bash
curl -X POST "http://localhost:8080/api/v1/moods" \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{ "value": 4 }'
```

**Corpo**
| Campo | Tipo | Regra |
|---|---|---|
| `value` | número | Obrigatório, de 1 a 5 (😞 🙁 😐 🙂 😄) |

**201 Created**
```json
{ "id": 57, "day": "2026-12-09", "value": 4 }
```
O app troca os botões por "Obrigado, até amanhã".

**409 Conflict** (já registrou hoje)
```json
{ "code": "MOOD_ALREADY_REGISTERED", "message": "Você já registrou seu humor hoje." }
```
O app trata como sucesso: mostra o agradecimento.

**422 Unprocessable Entity**
```json
{
  "code": "VALIDATION_ERROR",
  "message": "Verifique os campos informados.",
  "fields": { "value": "Escolha um valor de 1 a 5" }
}
```

---

## 2. Humor médio do time: `GET /team/mood`

**Quem pode:** quem tem equipe direta ativa (perfil `GESTOR`). Tela T08.

Média dos registros dos **subordinados diretos** (sem o próprio gestor) nos **últimos 7 dias**, contando hoje. O período é fixo, sem parâmetro. Os valores de cada pessoa nunca são devolvidos. Com menos de **3 respostas** no período, a média não aparece (RN28).

**Request**
```bash
curl -X GET "http://localhost:8080/api/v1/team/mood" -H "Authorization: Bearer $TOKEN_BRUNO"
```

**200 OK** (respostas suficientes)
```json
{
  "periodDays": 7,
  "from": "2026-12-03",
  "to": "2026-12-09",
  "answers": 4,
  "enoughAnswers": true,
  "average": 3.9
}
```
`average` com uma casa decimal. `answers` conta registros (uma pessoa que respondeu 3 dias conta 3).

**200 OK** (poucas respostas)
```json
{
  "periodDays": 7,
  "from": "2026-12-03",
  "to": "2026-12-09",
  "answers": 2,
  "enoughAnswers": false,
  "average": null
}
```
O app mostra "Poucas respostas para exibir".

**403 Forbidden** (quem pede não tem equipe direta)
```json
{ "code": "FORBIDDEN", "message": "Você não tem uma equipe para acompanhar." }
```

---

## 3. Cultura: `GET /culture` e `POST /culture`

**Quem pode:** `GET` todos; `POST` só RH (RF18). Tela T13.

### `GET /culture`
```bash
curl -X GET "http://localhost:8080/api/v1/culture" -H "Authorization: Bearer $TOKEN"
```

**200 OK**
```json
{
  "values": [
    { "id": 1, "title": "Cliente no centro", "body": "Toda decisão começa pelo que o cliente precisa." },
    { "id": 3, "title": "Transparência",     "body": "Falamos abertamente sobre erros e aprendizados." }
  ],
  "policies": [
    {
      "id": 2,
      "title": "Política de home office",
      "body": "Quem pode, como combinar os dias e o que a empresa oferece.",
      "fileUrl": "https://exemplo.com/politicas/home-office.pdf",
      "createdAt": "2026-12-08T10:00:00-03:00"
    }
  ]
}
```
- `values`: itens `VALUE`, em ordem de criação. `policies`: itens `POLICY`, mais novos primeiro.
- `fileUrl` pode ser `null`. Não há upload no MVP: o RH informa um link para o documento, e o app mostra o botão "Baixar documento" quando ele existe.

### `POST /culture`
```bash
curl -X POST "http://localhost:8080/api/v1/culture" \
  -H "Authorization: Bearer $TOKEN_CARLA" \
  -H "Content-Type: application/json" \
  -d '{
    "kind": "POLICY",
    "title": "Política de férias",
    "body": "Como pedir férias e com quanta antecedência.",
    "fileUrl": "https://exemplo.com/politicas/ferias.pdf"
  }'
```

**Corpo**
| Campo | Tipo | Regra |
|---|---|---|
| `kind` | enum | Obrigatório: `VALUE` ou `POLICY` |
| `title` | texto | Obrigatório, 2 a 150 caracteres |
| `body` | texto | Obrigatório, até 2000 caracteres |
| `fileUrl` | texto ou `null` | URL `https://`. Só faz sentido em `POLICY` |

**201 Created**
```json
{
  "id": 4,
  "kind": "POLICY",
  "title": "Política de férias",
  "body": "Como pedir férias e com quanta antecedência.",
  "fileUrl": "https://exemplo.com/politicas/ferias.pdf",
  "createdAt": "2026-12-09T15:20:00-03:00"
}
```
Uma política nova aparece por 7 dias nas pendências da página inicial (`pendingActions`, tipo `POLICY`).

**422 Unprocessable Entity**
```json
{
  "code": "VALIDATION_ERROR",
  "message": "Verifique os campos informados.",
  "fields": { "kind": "Escolha valor ou política", "fileUrl": "Digite um link válido" }
}
```
**403 Forbidden** (`POST` por quem não é RH)

---

## 4. Notícias: `GET /news` e `POST /news`

**Quem pode:** `GET` todos; `POST` só RH (RF21, RF22). Tela T14.

Cada notícia vai para a empresa toda (`teamId: null`) ou para um time. Sem agendamento e sem rascunho: publicou, aparece.

### `GET /news`
Devolve as notícias que a pessoa pode ver: as da empresa toda e as dos times dela. O RH vê todas. Mais novas primeiro.

```bash
curl -X GET "http://localhost:8080/api/v1/news" -H "Authorization: Bearer $TOKEN"
```

**200 OK**
```json
[
  {
    "id": 3,
    "title": "Novo programa de mentoria",
    "body": "A partir de janeiro, cada pessoa nova terá um padrinho...",
    "teamId": null,
    "teamName": null,
    "authorName": "Carla Mendes",
    "publishedAt": "2026-12-09T09:00:00-03:00",
    "label": "Hoje"
  },
  {
    "id": 2,
    "title": "Atualização da política de home office",
    "body": "A política foi atualizada. Veja os detalhes em Cultura.",
    "teamId": null,
    "teamName": null,
    "authorName": "Carla Mendes",
    "publishedAt": "2026-12-08T16:30:00-03:00",
    "label": "Ontem"
  },
  {
    "id": 4,
    "title": "Retrospectiva da sprint na sexta",
    "body": "Sexta às 16h, na sala grande.",
    "teamId": 1,
    "teamName": "Produto",
    "authorName": "Carla Mendes",
    "publishedAt": "2026-12-07T11:00:00-03:00",
    "label": "Seg"
  }
]
```
`teamName` aparece como etiqueta "Só para Produto" no card.

### `POST /news`
```bash
curl -X POST "http://localhost:8080/api/v1/news" \
  -H "Authorization: Bearer $TOKEN_CARLA" \
  -H "Content-Type: application/json" \
  -d '{
    "title": "Confraternização de fim de ano",
    "body": "Dia 18/12, às 18h, no terraço.",
    "teamId": null
  }'
```

**Corpo**
| Campo | Tipo | Regra |
|---|---|---|
| `title` | texto | Obrigatório, 2 a 150 caracteres |
| `body` | texto | Obrigatório, até 5000 caracteres |
| `teamId` | número ou `null` | `null` = empresa toda. Senão, um time existente |

**201 Created:** a notícia no mesmo formato de um item do `GET /news`, com `"label": "Hoje"`.

**422 Unprocessable Entity**
```json
{
  "code": "VALIDATION_ERROR",
  "message": "Verifique os campos informados.",
  "fields": { "title": "Digite o título", "teamId": "Time não encontrado" }
}
```
**403 Forbidden** (`POST` por quem não é RH)

---

## 5. Enviar sugestão: `POST /suggestions`

**Quem pode:** todos (RF26). Tela T15.

Toda sugestão recebe um **código de protocolo** para acompanhar a resposta. Quando `anonymous` é `true`, o autor **não é gravado** no banco (`author_id` fica vazio, RN31 e RNF18): nem o RH nem o banco conseguem saber quem enviou. Não existe rota para listar as sugestões do próprio autor: a resposta só é consultada pelo protocolo, para sugestões anônimas e identificadas. O app deve deixar claro que, sem o protocolo, não dá para ver a resposta.

**Request**
```bash
curl -X POST "http://localhost:8080/api/v1/suggestions" \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "text": "Poderíamos ter uma sala silenciosa para foco.",
    "anonymous": true
  }'
```

**Corpo**
| Campo | Tipo | Regra |
|---|---|---|
| `text` | texto | Obrigatório, 10 a 2000 caracteres |
| `anonymous` | booleano | Obrigatório |

**201 Created**
```json
{
  "id": 12,
  "protocol": "NX-7K2P9Q",
  "anonymous": true,
  "status": "OPEN",
  "createdAt": "2026-12-09T11:42:00-03:00"
}
```
- `protocol`: `NX-` seguido de 6 caracteres aleatórios (letras maiúsculas e números, sem `0`, `O`, `1` e `I` para não confundir), único.
- O app mostra o protocolo num destaque com o botão "Copiar".

**422 Unprocessable Entity**
```json
{
  "code": "VALIDATION_ERROR",
  "message": "Verifique os campos informados.",
  "fields": { "text": "Escreva pelo menos 10 caracteres" }
}
```

---

## 6. Acompanhar pelo protocolo: `GET /suggestions/protocol/{code}`

**Quem pode:** qualquer usuário logado que tenha o código (RF27). Tela T15, campo "Acompanhar sugestão".

A busca não diferencia maiúsculas. A resposta nunca traz o autor.

**Request**
```bash
curl -X GET "http://localhost:8080/api/v1/suggestions/protocol/NX-7K2P9Q" -H "Authorization: Bearer $TOKEN"
```

**200 OK** (já respondida)
```json
{
  "protocol": "NX-7K2P9Q",
  "text": "Poderíamos ter uma sala silenciosa para foco.",
  "createdAt": "2026-12-09T11:42:00-03:00",
  "status": "ANSWERED",
  "reply": "Ótima ideia! A sala 3 vira sala de foco a partir de segunda.",
  "repliedAt": "2026-12-09T16:05:00-03:00"
}
```
Sem resposta ainda: `"status": "OPEN"`, `"reply": null`, `"repliedAt": null`.

**404 Not Found**
```json
{ "code": "NOT_FOUND", "message": "Nenhuma sugestão com este protocolo." }
```

---

## 7. Sugestões recebidas: `GET /suggestions`

**Quem pode:** RH. Tela T15, aba "Recebidas".

**Parâmetros (opcionais)**
| Parâmetro | Exemplo | Efeito |
|---|---|---|
| `status` | `status=OPEN` | Só `OPEN` ou só `ANSWERED`. Sem o parâmetro, vêm todas |

**Request**
```bash
curl -X GET "http://localhost:8080/api/v1/suggestions?status=OPEN" -H "Authorization: Bearer $TOKEN_CARLA"
```

**200 OK** (abertas primeiro, depois mais novas primeiro)
```json
[
  {
    "id": 12,
    "protocol": "NX-7K2P9Q",
    "text": "Poderíamos ter uma sala silenciosa para foco.",
    "anonymous": true,
    "authorName": null,
    "createdAt": "2026-12-09T11:42:00-03:00",
    "status": "OPEN",
    "reply": null,
    "repliedAt": null
  },
  {
    "id": 11,
    "protocol": "NX-H4M8TZ",
    "text": "Seria bom ter os slides do workshop depois do evento.",
    "anonymous": false,
    "authorName": "Diego Rocha",
    "createdAt": "2026-12-08T17:10:00-03:00",
    "status": "OPEN",
    "reply": null,
    "repliedAt": null
  }
]
```
`authorName` é sempre `null` quando `anonymous` é `true`.

**403 Forbidden** (quem pede não é RH)

---

## 8. Responder sugestão: `POST /suggestions/{id}/reply`

**Quem pode:** RH (RF27). Tela T15, aba "Recebidas".

Grava a resposta e muda o status para `ANSWERED`. Responder de novo substitui a resposta anterior e atualiza `repliedAt`.

**Request**
```bash
curl -X POST "http://localhost:8080/api/v1/suggestions/12/reply" \
  -H "Authorization: Bearer $TOKEN_CARLA" \
  -H "Content-Type: application/json" \
  -d '{ "reply": "Ótima ideia! A sala 3 vira sala de foco a partir de segunda." }'
```

**Corpo**
| Campo | Tipo | Regra |
|---|---|---|
| `reply` | texto | Obrigatório, 2 a 2000 caracteres |

**200 OK:** a sugestão no formato de um item do `GET /suggestions`, com `"status": "ANSWERED"`, `reply` e `repliedAt` preenchidos.

**422 Unprocessable Entity**
```json
{
  "code": "VALIDATION_ERROR",
  "message": "Verifique os campos informados.",
  "fields": { "reply": "Escreva a resposta" }
}
```
**403 Forbidden** (quem pede não é RH) · **404 Not Found**
```json
{ "code": "NOT_FOUND", "message": "Sugestão não encontrada." }
```
