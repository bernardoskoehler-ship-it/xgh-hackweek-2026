# X.G.H Solutions — Hack Week +Devs2Blu 2026

Projeto da equipe **X.G.H Solutions (EQ12)** para a **Hack Week +Devs2Blu 2026 — 6ª Edição**, realizada de **07/12/2026 a 11/12/2026**.

> 🌐 **Site de planejamento:** [bernardoskoehler-ship-it.github.io/xgh-hackweek-2026](https://bernardoskoehler-ship-it.github.io/xgh-hackweek-2026/) — visão da plataforma, equipe, análise do problema, cargos, padrão visual e cronograma.
>
> 🧭 **Plano do programa:** [bernardoskoehler-ship-it.github.io/xgh-hackweek-2026/plano.html](https://bernardoskoehler-ship-it.github.io/xgh-hackweek-2026/plano.html) — telas, API, organização do código e tarefas de cada integrante.

## 🎯 Desafio

**Desafio #12 — Plataforma corporativa de cultura, gestão de pessoas e capacitação interna**
**Empresa proponente:** Premiersoft

### O problema

Informações sobre valores, políticas, estrutura organizacional e capacitação costumam ficar espalhadas em e-mails, pastas, apresentações e planilhas. Isso gera:

- Integração lenta de novos colaboradores, que não sabem onde buscar informações ou a quem recorrer;
- Pouca clareza sobre a estrutura da empresa e os caminhos de carreira;
- Oportunidades de capacitação com baixa visibilidade;
- Falta de canais simples para ouvir os colaboradores;
- Gestão de pessoas e treinamentos em planilhas desconectadas.

### A nossa ideia

Um **MVP de plataforma interna** que conecta **cultura, comunicação, gestão de pessoas e capacitação** em um só lugar, atendendo três perfis:

| Perfil | O que faz na plataforma |
|---|---|
| **Colaborador** | Consulta valores, políticas e onboarding, lê notícias, registra humor, envia feedbacks, faz trilhas de capacitação e vê sua posição e caminho de carreira |
| **Gestor** | Tudo do colaborador + acompanha a evolução e o clima do seu time |
| **RH (Admin)** | Cadastra colaboradores, times, cargos, conteúdos, notícias, pesquisas e trilhas, e acompanha indicadores |

### Funcionalidades planejadas

> 📋 Requisitos priorizados para a entrega do hackathon (P1, P2 e P3): [`docs/requisitos-hackathon.md`](docs/requisitos-hackathon.md)
>
> 🔌 Contratos da API, com exemplos em cURL: [`docs/api/`](docs/api/README.md)

- 📚 **Cultura e onboarding** — valores, políticas, guias de onboarding e materiais de apoio centralizados
- 📰 **Notícias internas** — publicação e feed de comunicados
- 😊 **Pesquisas de humor e clima** — termômetro diário de humor e pesquisas de clima
- 💬 **Sugestões e feedbacks** — canal com opção de envio anônimo
- 👥 **Colaboradores e times** — cadastro de pessoas e vinculação aos times
- 🌳 **Organograma** — composição e visualização da estrutura da empresa
- 🎓 **Trilhas de capacitação** — criação de trilhas e acompanhamento da evolução de cada colaborador
- 🚀 **Carreira** — posição de cada pessoa na organização e seu caminho de desenvolvimento profissional

### Tecnologias

| Parte | Tecnologia |
|---|---|
| Back-end | Java 21 + Spring Boot 3 |
| Front-end | Flutter (web) |
| Banco de dados | MySQL 8.4 |
| Infra | Docker Compose + GitHub Actions |

> 📐 Detalhes de telas, API, banco e estrutura do código no [plano do programa](https://bernardoskoehler-ship-it.github.io/xgh-hackweek-2026/plano.html). Contratos da API em [`docs/api/`](docs/api/) e esquema do banco em [`docs/banco/V1__schema.sql`](docs/banco/V1__schema.sql).

> Escopo ainda em definição — este README será atualizado ao longo da semana.

## 👥 Equipe

| Integrante | Trilha | Papel no projeto |
|---|---|---|
| **Bernardo Schmidt Koehler** ⭐ | Java — SENAI | Líder da equipe, arquitetura e desenvolvimento full stack |
| **Carlos Eduardo Land** | Java — SENAI | Apoio ao front-end |
| **Fernando Robson Romero Rosado Viana da Costa** | Flutter — SENAC | Front-end e padrão visual |
| **Gabriel Deeke Schwarz** | C# — PROWAY | Back-end |
| **Carimo Armando Jorge** | DevOps — SENAC | Integração e testes (conecta todo o projeto e faz os testes) |

## 🌿 Fluxo de trabalho

> [!IMPORTANT]
> **Pull Requests sempre para a `develop`, nunca para a `main`.**
> Ao abrir o PR no GitHub, troque o destino (*base*) de `main` para `develop`.
> Antes de criar sua branch: `git checkout develop && git pull`, depois `git checkout -b feature/nome-da-feature`.

- `main` — versão estável, usada para entregas e apresentação
- `develop` — integração das funcionalidades em desenvolvimento
- Cada funcionalidade é desenvolvida em uma branch própria (`feature/nome-da-feature`) criada a partir da `develop` e integrada via **Pull Request** para a `develop`
- Todo PR para a `develop` precisa da aprovação do líder (Bernardo)
- A `main` não aceita push direto: só recebe a `develop`, por PR, e o merge é feito pelo líder
