# Requisitos — Entrega do Hackathon (até 11/12/2026)

> Recorte do documento completo de requisitos (`requisitos.md`, ainda fora do repositório) para o que cabe até a apresentação da Hack Week (Desafio #12 — Premiersoft).
> Os IDs são os mesmos do documento completo, para manter a rastreabilidade. Itens marcados com *(simplificado)* têm a regra reduzida para o hackathon.

## Prioridades

- **P1 — Essencial:** precisa funcionar na demonstração.
- **P2 — Simplificado:** entra numa versão mínima.
- **P3 — Se der tempo:** primeiro a ser cortado.

## Perfis

Três perfis no hackathon: **Colaborador**, **Gestor** (colaborador com equipe) e **RH** (que também faz o papel de Admin e Editor).

## Implantação

Uma única instalação, com dados de exemplo da empresa carregados automaticamente no deploy. Os requisitos de várias empresas, cobrança e LGPD contratual ficam para depois (ver "Fora do hackathon").

---

## P1 — Essencial

### Acesso e pessoas
- **RF01** — O RH cadastra, edita e inativa colaboradores (nome, e-mail, cargo, unidade, gestor direto, times).
- **RF03** *(simplificado)* — Login com e-mail e senha. Não há cadastro público: o RH cria a conta com uma senha inicial e repassa o acesso à pessoa, que só entra. A pessoa não troca a própria senha no MVP: se esquecer, o RH define uma nova. Sem convite nem recuperação por e-mail. Usuários de exemplo já vêm com senha definida.
- **RN01** — O e-mail é único. Não há autocadastro.
- **RN02** — Colaborador inativado perde o acesso e não é excluído.

### Organograma e perfil
- **RF06** *(simplificado)* — Unidades, cargos e times vêm dos dados de exemplo; o RH os escolhe no cadastro de pessoas, sem tela para criá-los.
- **RF07** — O RH define o gestor direto de cada colaborador.
- **RF08** — Todos visualizam o organograma e abrem o perfil de qualquer pessoa.
- **RF15** — Todos visualizam o perfil de outros colaboradores.
- **RN03** — No máximo um gestor direto por pessoa.
- **RN04** — A hierarquia não pode ter ciclos.
- **RN08** — O gestor só edita responsabilidades dos seus subordinados diretos.
- **RN13** — Dados corporativos são visíveis a todos.

### Trilhas
- **RF29** *(simplificado)* — Cursos internos com módulos (texto, link ou vídeo incorporado) e um quiz com nota mínima. No MVP, vêm dos dados de exemplo, sem tela de criação.
- **RF31** *(simplificado)* — Trilhas como sequência de cursos, vindas dos dados de exemplo, sem tela de criação.
- **RF32** *(simplificado)* — O RH atribui trilhas a uma pessoa ou a um time, como obrigatórias, com prazo.
- **RF33** — A trilha de onboarding é atribuída automaticamente no cadastro.
- **RF34** — O colaborador vê o catálogo de trilhas abertas e se inscreve.
- **RF36** *(simplificado)* — O colaborador acompanha o próprio progresso. O certificado é apenas um selo de "concluído" no perfil.
- **RF39** — O gestor acompanha o progresso dos subordinados diretos.
- **RF40** — O RH vê o status de conclusão por pessoa.
- **RN17 a RN20** — Visibilidade do progresso: colaborador vê tudo, gestor imediato vê o progresso sem as notas, RH vê só o status, colegas não veem nada.
- **RN32** — Onboarding obrigatório, com prazo a partir da admissão.
- **RN33** — Curso concluído = todos os módulos vistos + nota mínima no quiz.
- **RN37** *(simplificado)* — Trilha obrigatória atrasada aparece destacada para o colaborador, o gestor e o RH. Sem envio de e-mail.
- **RN42** — Trilha em que a pessoa se inscreveu por conta própria não tem prazo nem cobrança.

### Transversal
- **RF43** — Página inicial com pendências, notícias e cursos em andamento.

## P2 — Simplificado

- **RF09** — O gestor cadastra as responsabilidades das pessoas da sua equipe. No núcleo, o perfil mostra as responsabilidades dos dados de exemplo só para leitura; a edição entra se sobrar tempo.
- **RF18** *(simplificado)* — Valores e políticas, com documentos para baixar, na tela "Cultura e onboarding", junto com o progresso do onboarding. Conteúdo vindo dos dados de exemplo.
- **RF21 / RF22** *(simplificado)* — O RH publica notícias para a empresa toda ou para um time. Sem agendamento nem rascunho.
- **RF25** — Registro diário de humor.
- **RN30** — No máximo um registro de humor por dia.
- **RN28** *(aplicado ao humor)* — O gestor vê só a média do time, e apenas com no mínimo 3 respostas no período.
- **RF26 / RF27** *(simplificado)* — Sugestões identificadas ou anônimas. O RH responde, e o autor anônimo acompanha a resposta por um código de protocolo.
- **RN31** — Em sugestão anônima, o autor não fica gravado no banco.

## P3 — Se der tempo

- **RF23 / RF24** — Pesquisa de clima com perguntas de escala.
- **RF20** — Busca global.

---

## Requisitos não funcionais do hackathon

- **RNF02** — Aplicação em containers, com subida por um único comando (`docker compose up`).
- **RNF03** *(simplificado)* — Deploy automático do ambiente de demonstração a cada push na branch principal.
- **RNF04** — Migrações de banco versionadas, com os dados de exemplo carregados automaticamente.
- **RNF10** — Senhas com hash (bcrypt).
- **RNF11** — Permissões validadas no back-end, não só escondidas na tela.
- **RNF18** — Anonimato garantido no banco (sugestões anônimas sem o autor gravado).
- **RNF21** *(ajustado)* — Uso no computador. Telas legíveis e com bom contraste. A conformidade com WCAG não é meta, porque o Flutter web tem limitações de acessibilidade.
- **RNF26** — API documentada (Swagger/OpenAPI).
- **RNF27** *(simplificado)* — Testes automatizados para as regras críticas: hierarquia sem ciclos, visibilidade do progresso e conclusão de curso.

---

## Fora do hackathon (mantido no documento completo)

- Caminho de carreira (RF13, RF14), telas do RH para criar cursos, trilhas e a estrutura da empresa, e troca da própria senha: cortados em 09/12 para reduzir o escopo (o projeto ficou com 12 telas, seguindo o Figma).
- Instalação separada por cliente, configurações por cliente e módulos liga/desliga (RNF01, RF45, RF46).
- Importação de colaboradores por CSV e convite por e-mail (RF02, RF03 completo).
- Ausências e substitutos (RF10–RF12, RN09–RN12).
- Cursos externos com comprovante e aprovação (RF30, RF37, RF38, RN35, RN36).
- Validade e reciclagem de certificações (RF41, RN38, RN39).
- Políticas versionadas com ciência obrigatória (RF19, RN23, RN24).
- Notificações por e-mail, relatórios exportáveis e auditoria (RF42, RF44, RNF14).
- Requisitos de LGPD contratual e operação: DPA, retenção, região, backup e disponibilidade (RNF07, RNF08, RNF17, RNF19, RNF20).
