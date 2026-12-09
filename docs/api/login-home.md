# Nexus MVP – Login (POST) e Home (GET)

Base URL de exemplo: `https://api.nexus.exemplo.com/api/v1`
Troque pelo endereço real (ex.: `http://localhost:8080/api/v1`).

> **Não existe cadastro público.** Toda conta é criada pelo RH (`POST /people`, com senha inicial). A pessoa recebe o e-mail e a senha do RH e só faz o login abaixo.

---

## 1. Login: `POST /auth/login`

**Request**
```bash
curl -X POST "https://api.nexus.exemplo.com/api/v1/auth/login" \
  -H "Content-Type: application/json" \
  -d '{
    "email": "ana.souza@empresa.com",
    "password": "Senha@123"
  }'
```

**200 OK**
```json
{
  "accessToken": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJzdWIiOiJ1MSJ9.assinatura",
  "tokenType": "Bearer",
  "expiresIn": 3600,
  "user": {
    "id": "u1",
    "name": "Ana Souza",
    "email": "ana.souza@empresa.com",
    "role": "COLABORADOR"
  }
}
```

**401 Unauthorized** (e-mail ou senha incorretos)
```json
{ "code": "INVALID_CREDENTIALS", "message": "E-mail ou senha incorretos." }
```

**422 Unprocessable Entity** (campo vazio ou e-mail inválido)
```json
{
  "code": "VALIDATION_ERROR",
  "message": "Verifique os campos informados.",
  "fields": { "email": "Digite um e-mail válido", "password": "Digite sua senha" }
}
```

---

## 2. Home: `GET /home`

Usa o token recebido no login.

**Request**
```bash
export TOKEN="eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJzdWIiOiJ1MSJ9.assinatura"

curl -X GET "https://api.nexus.exemplo.com/api/v1/home" \
  -H "Authorization: Bearer $TOKEN" \
  -H "Accept: application/json"
```

**200 OK**
```json
{
  "greeting": {
    "name": "Ana",
    "position": "Dev Júnior",
    "team": "Produto"
  },
  "onboarding": {
    "title": "Primeiros passos",
    "progressPercent": 60,
    "next": "Ler o código de conduta"
  },
  "currentPath": {
    "id": "p3",
    "title": "Comunicação",
    "progressPercent": 40,
    "nextLesson": "Escuta ativa"
  },
  "latestNews": [
    { "id": "n1", "title": "Novo programa de mentoria", "label": "Hoje" },
    { "id": "n2", "title": "Atualização da política de home office", "label": "Ontem" },
    { "id": "n3", "title": "Boas-vindas aos novos colegas", "label": "Seg" }
  ],
  "contacts": [
    { "id": "u10", "name": "Carla", "relation": "RH" },
    { "id": "u3",  "name": "Bruno", "relation": "Meu gestor" },
    { "id": "u7",  "name": "Diego", "relation": "Meu padrinho" }
  ],
  "weekAgenda": [
    { "id": "e1", "title": "Integração de novos",  "label": "Seg 9h" },
    { "id": "e2", "title": "1:1 com gestor",       "label": "Qua 14h" },
    { "id": "e3", "title": "Workshop de feedback", "label": "Sex 10h" }
  ],
  "pendingActions": [
    { "id": "s1", "title": "Pesquisa de clima",       "label": "Até sexta" },
    { "id": "d1", "title": "Política de home office", "label": "Ler" },
    { "id": "m3", "title": "Módulo 3 da trilha",      "label": "30 min" }
  ],
  "highlights": [
    { "id": "u7",  "name": "Diego",  "label": "Aniversário" },
    { "id": "u11", "name": "Júlia",  "label": "Nova no time" },
    { "id": "u12", "name": "Rafael", "label": "1 ano de casa" }
  ]
}
```

Observações:
- Blocos sem dados voltam como lista vazia (`[]`), nunca omitidos.
- `label` já vem pronto ("Hoje", "Seg 9h", "Até sexta") para simplificar o front no MVP.
- Os botões "Como você está hoje?" ficam só na tela por enquanto, sem endpoint.

**401 Unauthorized** (token ausente, inválido ou expirado: o front volta para a tela de login)
```json
{ "code": "UNAUTHORIZED", "message": "Sessão expirada. Entre novamente." }
```
