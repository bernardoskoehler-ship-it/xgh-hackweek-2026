# Página inicial: `GET /home`

Endereço: `http://localhost:8080/api/v1` · Convenções e erros: [README.md](README.md) · Tela: T02

**Quem pode:** qualquer usuário logado. A resposta é sempre do usuário do token.

Uma chamada só traz todos os blocos da página inicial. O registro do humor ("Como você está hoje?") usa `POST /moods`, descrito em [comunicacao.md](comunicacao.md).

**Request**
```bash
export TOKEN="eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJzdWIiOiIxIiwicm9sZSI6IkNPTEFCT1JBRE9SIn0.assinatura"

curl -X GET "http://localhost:8080/api/v1/home" \
  -H "Authorization: Bearer $TOKEN" \
  -H "Accept: application/json"
```

**200 OK** (Ana Souza, colaboradora)
```json
{
  "greeting": {
    "name": "Ana",
    "position": "Dev Júnior",
    "team": "Produto"
  },
  "moodToday": null,
  "onboarding": {
    "pathId": 1,
    "title": "Primeiros passos",
    "progressPercent": 60,
    "next": "Ler o código de conduta",
    "nextCourseId": 2,
    "nextModuleId": 4,
    "dueDate": "2026-12-31",
    "label": "Até 31/12"
  },
  "currentPath": {
    "id": 3,
    "title": "Comunicação",
    "progressPercent": 40,
    "nextLesson": "Escuta ativa",
    "nextCourseId": 4,
    "nextModuleId": 13
  },
  "latestNews": [
    { "id": 3, "title": "Novo programa de mentoria", "label": "Hoje" },
    { "id": 2, "title": "Atualização da política de home office", "label": "Ontem" },
    { "id": 1, "title": "Boas-vindas aos novos colegas", "label": "Seg" }
  ],
  "contacts": [
    { "id": 3, "name": "Carla", "relation": "RH" },
    { "id": 2, "name": "Bruno", "relation": "Meu gestor" },
    { "id": 4, "name": "Diego", "relation": "Meu padrinho" }
  ],
  "weekAgenda": [
    { "id": 1, "title": "Integração de novos",  "label": "Seg 9h" },
    { "id": 2, "title": "1:1 com gestor",       "label": "Qua 14h" },
    { "id": 3, "title": "Workshop de feedback", "label": "Sex 10h" }
  ],
  "pendingActions": [
    { "type": "MODULE", "targetId": 4, "courseId": 2, "title": "Ler o código de conduta", "label": "Até 31/12" },
    { "type": "MODULE", "targetId": 5, "courseId": 2, "title": "Canais de denúncia",      "label": "Até 31/12" },
    { "type": "POLICY", "targetId": 2, "courseId": null, "title": "Política de home office", "label": "Ler" }
  ],
  "highlights": [
    { "id": 4, "name": "Diego",  "label": "Aniversário" },
    { "id": 9, "name": "Júlia",  "label": "Nova no time" },
    { "id": 5, "name": "Rafael", "label": "1 ano de casa" }
  ],
  "teamAlerts": null,
  "rhSummary": null
}
```

**Cartões extras por perfil**

Para `COLABORADOR`, `teamAlerts` e `rhSummary` vêm `null`. Para os outros perfis:

Gestor (Bruno Lima), `teamAlerts`: trilhas **obrigatórias** atrasadas das pessoas da equipe direta. Lista vazia `[]` se ninguém está atrasado.
```json
"teamAlerts": [
  { "userId": 4, "name": "Diego Rocha", "pathTitle": "Segurança da informação", "label": "Atrasado 2 dias" }
],
"rhSummary": null
```

RH (Carla Mendes), `rhSummary`: números da empresa toda.
```json
"teamAlerts": null,
"rhSummary": {
  "completionPercent": 62,
  "overdueCount": 1,
  "openSuggestions": 2
}
```
- `completionPercent`: atribuições obrigatórias concluídas ÷ total de atribuições obrigatórias de pessoas ativas, arredondado.
- `overdueCount`: atribuições obrigatórias com status `OVERDUE`.
- `openSuggestions`: sugestões com status `OPEN`.

Uma pessoa `RH` que também tem equipe direta recebe os dois cartões preenchidos.

**De onde vem cada bloco**

| Bloco | Origem no banco | Sem dados |
|---|---|---|
| `greeting` | Usuário logado: primeiro nome, cargo e primeiro time (menor id) | Nunca vazio. `team` vem `null` se a pessoa não tem time |
| `moodToday` | Registro em `moods` do usuário com `day` = hoje. Vem o `value` (1 a 5) | `null`: mostrar os botões de humor |
| `onboarding` | Atribuição da trilha com `onboarding = true` e o primeiro módulo ainda não visto, na ordem dos cursos e dos módulos | `null` se a pessoa não tem onboarding ou já o concluiu |
| `currentPath` | Trilha em andamento (`IN_PROGRESS`) mais recente que não seja o onboarding, com o próximo módulo | `null` |
| `latestNews` | As 3 notícias mais novas para a empresa toda (`team_id` vazio) ou para um time da pessoa | `[]` |
| `contacts` | Uma pessoa do RH (a ativa de menor id), o gestor direto e o padrinho (`buddy_id`). Quem não existe fica de fora | `[]` |
| `weekAgenda` | Eventos da semana atual (segunda a domingo) na tabela `events`, da empresa toda ou de um time da pessoa. No MVP, só dados de exemplo | `[]` |
| `pendingActions` | Módulos não vistos de trilhas **obrigatórias**, ordenados pelo prazo, e políticas (`culture_items` do tipo `POLICY`) criadas nos últimos 7 dias. No máximo 5 itens | `[]` |
| `highlights` | Aniversários (`birth_date`) desta semana, pessoas admitidas há menos de 30 dias e aniversários de empresa (`admission_date`) desta semana. Só pessoas ativas, no máximo 6 | `[]` |
| `teamAlerts` | Ver acima | `[]` para gestor; `null` para quem não é gestor |
| `rhSummary` | Ver acima | `null` para quem não é RH |

**Regras dos campos `label`**
| Caso | Exemplo |
|---|---|
| Notícia de hoje, de ontem ou desta semana | "Hoje", "Ontem", "Seg" |
| Notícia mais antiga | "02/12" |
| Evento | dia da semana abreviado + hora: "Seg 9h", "Qua 14h30" |
| Pendência com prazo | "Até 31/12" |
| Pendência atrasada | "Atrasado 2 dias" |
| Política nova | "Ler" |

**Tipos em `pendingActions`**
| `type` | `targetId` | Para onde o app leva |
|---|---|---|
| `MODULE` | id do módulo (`courseId` vem preenchido) | T06, no curso `courseId`, aberto no módulo |
| `POLICY` | id do item de cultura (`courseId` é `null`) | T10 Cultura e onboarding |

Observações:
- Blocos de lista sem dados voltam como `[]`, nunca omitidos. Blocos de objeto sem dados voltam como `null`.
- `label` já vem pronto ("Hoje", "Seg 9h", "Até 31/12") para simplificar o front no MVP.
- Depois de `POST /moods`, o app não precisa recarregar a página: basta trocar os botões pelo agradecimento.
- Clicar num contato ou num destaque abre o perfil (T04) pelo `id`. Clicar numa notícia abre a T11.

**401 Unauthorized** (token ausente, inválido ou expirado: o front volta para a tela de login)
```json
{ "code": "UNAUTHORIZED", "message": "Sessão expirada. Entre novamente." }
```
