# Autenticação: login, usuário logado e troca de senha

Endereço: `http://localhost:8080/api/v1` · Convenções e erros: [README.md](README.md)

> **Não existe cadastro público.** Toda conta é criada pelo RH (`POST /people`, com senha inicial). A pessoa recebe o e-mail e a senha do RH e só faz o login abaixo. Se esquecer a senha, fala com o RH, que define uma nova em `PUT /people/{id}`.

---

## 1. Login: `POST /auth/login`

**Quem pode:** aberta (sem token).

**Request**
```bash
curl -X POST "http://localhost:8080/api/v1/auth/login" \
  -H "Content-Type: application/json" \
  -d '{
    "email": "ana.souza@empresa.com",
    "password": "Senha@123"
  }'
```

**Corpo**
| Campo | Tipo | Regra |
|---|---|---|
| `email` | texto | Obrigatório, e-mail válido. Comparado sem diferenciar maiúsculas |
| `password` | texto | Obrigatório |

**200 OK**
```json
{
  "accessToken": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJzdWIiOiIxIiwicm9sZSI6IkNPTEFCT1JBRE9SIn0.assinatura",
  "tokenType": "Bearer",
  "expiresIn": 3600,
  "user": {
    "id": 1,
    "name": "Ana Souza",
    "email": "ana.souza@empresa.com",
    "role": "COLABORADOR"
  }
}
```

**401 Unauthorized** (e-mail ou senha incorretos, ou usuário inativo)
```json
{ "code": "INVALID_CREDENTIALS", "message": "E-mail ou senha incorretos." }
```
A mensagem é a mesma nos três casos, para não revelar quais e-mails existem nem quem foi inativado (RN02).

**422 Unprocessable Entity** (campo vazio ou e-mail inválido)
```json
{
  "code": "VALIDATION_ERROR",
  "message": "Verifique os campos informados.",
  "fields": { "email": "Digite um e-mail válido", "password": "Digite sua senha" }
}
```

**O que o app faz:** guarda o `accessToken` (no Flutter web, em `shared_preferences`), guarda o `user` na sessão e vai para a página inicial. O menu é montado pelo `role`.

---

## 2. Usuário logado: `GET /auth/me`

**Quem pode:** qualquer usuário logado.

Usada quando o app é reaberto e já existe um token salvo: confirma que o token ainda vale e devolve os dados para montar o menu e a barra superior.

**Request**
```bash
curl -X GET "http://localhost:8080/api/v1/auth/me" \
  -H "Authorization: Bearer $TOKEN"
```

**200 OK**
```json
{
  "id": 1,
  "name": "Ana Souza",
  "email": "ana.souza@empresa.com",
  "role": "COLABORADOR",
  "initials": "AS",
  "position": { "id": 1, "name": "Dev Júnior" },
  "unit": { "id": 1, "name": "Blumenau" },
  "teams": [ { "id": 1, "name": "Produto" } ],
  "manager": { "id": 2, "name": "Bruno Lima" }
}
```
- `initials`: primeira letra do primeiro e do último nome, para o avatar (não há foto no MVP).
- `manager` é `null` para quem não tem gestor direto (ex.: Marcos Prado, o diretor).

**401 Unauthorized** (token ausente, inválido ou expirado; o app apaga o token e volta para o login)
```json
{ "code": "UNAUTHORIZED", "message": "Sessão expirada. Entre novamente." }
```

