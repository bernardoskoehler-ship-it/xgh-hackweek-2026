-- =============================================================================
-- Nexus · V2: dados de exemplo
-- Mesmos IDs e valores dos contratos em docs/api/ (tabela "Dados de exemplo"
-- do README). A demonstração é em 11/12/2026: as datas foram escolhidas para
-- que, nessa semana, a Ana tenha onboarding em andamento, o Diego tenha uma
-- trilha atrasada e o time Produto tenha humor suficiente para a média.
--
-- Senha de todos os usuários: Senha@123 (bcrypt, custo 10).
-- A Júlia Alves (id 9) NÃO está aqui: a Carla a cadastra ao vivo na demo.
-- Horários no fuso de Brasília.
-- =============================================================================

SET NAMES utf8mb4;

-- -----------------------------------------------------------------------------
-- Estrutura da empresa (sem tela de cadastro no MVP)
-- -----------------------------------------------------------------------------
INSERT INTO units (id, name) VALUES
  (1, 'Blumenau');

INSERT INTO positions (id, name, next_position_id) VALUES
  (3, 'Tech Lead',      NULL),
  (2, 'Dev Pleno',      3),
  (1, 'Dev Júnior',     2),
  (4, 'Analista de RH', NULL),
  (5, 'Designer',       NULL),
  (6, 'QA',             NULL),
  (7, 'Diretor',        NULL),
  (8, 'Advogada',       NULL),
  (9, 'Vendedor',       NULL);

INSERT INTO teams (id, name) VALUES
  (1, 'Produto'),
  (2, 'Pessoas'),
  (3, 'Jurídico'),
  (4, 'Comercial'),
  (5, 'Diretoria');

-- -----------------------------------------------------------------------------
-- Pessoas (ordem de inserção respeita gestor e padrinho)
-- -----------------------------------------------------------------------------
INSERT INTO users (id, name, email, password_hash, role, position_id, unit_id, manager_id, buddy_id,
                   admission_date, birth_date, education, show_education, active) VALUES
  (6, 'Marcos Prado', 'marcos.prado@empresa.com', '$2b$10$LENL1hb2JNNZQediDusYruteB8ctDRk7b/TEDLR5h9EaC8gH9T7Z6',
      'GESTOR',      7, 1, NULL, NULL, '2015-02-02', '1978-04-22', 'Administração, FURB (2001)', TRUE, TRUE),
  (2, 'Bruno Lima',   'bruno.lima@empresa.com',   '$2b$10$LENL1hb2JNNZQediDusYruteB8ctDRk7b/TEDLR5h9EaC8gH9T7Z6',
      'GESTOR',      3, 1, 6,    NULL, '2023-03-01', '1990-08-15', 'Ciência da Computação, FURB (2019)', TRUE, TRUE),
  (3, 'Carla Mendes', 'carla.mendes@empresa.com', '$2b$10$LENL1hb2JNNZQediDusYruteB8ctDRk7b/TEDLR5h9EaC8gH9T7Z6',
      'RH',          4, 1, 6,    NULL, '2021-07-12', '1992-02-03', 'Psicologia, UFSC (2015)', FALSE, TRUE),
  (4, 'Diego Rocha',  'diego.rocha@empresa.com',  '$2b$10$LENL1hb2JNNZQediDusYruteB8ctDRk7b/TEDLR5h9EaC8gH9T7Z6',
      'COLABORADOR', 2, 1, 2,    NULL, '2022-05-09', '1995-12-10', NULL, FALSE, TRUE),
  (5, 'Rafael Costa', 'rafael.costa@empresa.com', '$2b$10$LENL1hb2JNNZQediDusYruteB8ctDRk7b/TEDLR5h9EaC8gH9T7Z6',
      'COLABORADOR', 6, 1, 2,    NULL, '2025-12-10', '1998-06-30', NULL, FALSE, TRUE),
  (1, 'Ana Souza',    'ana.souza@empresa.com',    '$2b$10$LENL1hb2JNNZQediDusYruteB8ctDRk7b/TEDLR5h9EaC8gH9T7Z6',
      'COLABORADOR', 1, 1, 2,    4,    '2026-12-01', '2001-09-18', 'Sistemas de Informação, FURB (2025)', TRUE, TRUE),
  (7, 'Paula Reis',   'paula.reis@empresa.com',   '$2b$10$LENL1hb2JNNZQediDusYruteB8ctDRk7b/TEDLR5h9EaC8gH9T7Z6',
      'COLABORADOR', 8, 1, 6,    NULL, '2020-10-05', '1988-11-27', NULL, FALSE, TRUE),
  (8, 'Lucas Neri',   'lucas.neri@empresa.com',   '$2b$10$LENL1hb2JNNZQediDusYruteB8ctDRk7b/TEDLR5h9EaC8gH9T7Z6',
      'COLABORADOR', 9, 1, 6,    NULL, '2019-03-18', '1993-01-09', NULL, FALSE, FALSE);

INSERT INTO team_members (team_id, user_id) VALUES
  (1, 2), (1, 1), (1, 4), (1, 5),
  (2, 3),
  (3, 7),
  (4, 8),
  (5, 6);

INSERT INTO responsibilities (id, user_id, description, position) VALUES
  (1, 2, 'Arquitetura do produto', 1),
  (2, 2, 'Revisão de código do time', 2),
  (3, 2, 'Contratação de devs', 3),
  (4, 1, 'Telas do aplicativo web', 1),
  (5, 1, 'Correção de bugs da sprint', 2),
  (6, 4, 'API de pagamentos', 1),
  (7, 4, 'Padrinho de quem chega no time', 2),
  (8, 5, 'Testes de regressão', 1),
  (9, 3, 'Onboarding e cadastro de pessoas', 1),
  (10, 3, 'Comunicação interna', 2),
  (11, 6, 'Estratégia e metas da empresa', 1),
  (12, 7, 'Contratos e LGPD', 1);

-- -----------------------------------------------------------------------------
-- Cursos, módulos e quizzes
-- -----------------------------------------------------------------------------
INSERT INTO courses (id, title, description, min_score) VALUES
  (1, 'Conheça a Premiersoft', 'História, áreas e jeito de trabalhar da empresa.', 70),
  (2, 'Código de conduta', 'O que esperamos de cada pessoa e como relatar problemas.', 70),
  (3, 'Segurança da informação no dia a dia', 'Senhas, golpes e cuidados com dados de clientes.', 70),
  (4, 'Comunicação no trabalho', 'Como ouvir e perguntar melhor no dia a dia.', 70),
  (5, 'Feedback que ajuda', 'Dar e receber feedback com clareza e respeito.', 70);

INSERT INTO course_modules (id, course_id, position, type, title, content) VALUES
  (1,  1, 1, 'TEXT',  'Nossa história', 'A Premiersoft nasceu em Blumenau e hoje atende clientes no Brasil inteiro. Aqui você conhece as áreas da empresa e como elas se conectam.'),
  (2,  1, 2, 'VIDEO', 'Mensagem do diretor', 'https://www.youtube.com/embed/dQw4w9WgXcQ'),
  (3,  1, 3, 'LINK',  'Mapa das áreas', 'https://exemplo.com/onboarding/mapa-das-areas'),
  (4,  2, 1, 'TEXT',  'Ler o código de conduta', 'Respeito, honestidade e cuidado com as pessoas e com os dados. Leia os pontos principais do nosso código de conduta.'),
  (5,  2, 2, 'TEXT',  'Canais de denúncia', 'Qualquer pessoa pode relatar um problema, inclusive de forma anônima. Veja os canais e o que acontece depois do relato.'),
  (6,  3, 1, 'TEXT',  'Senhas e acessos', 'Use senhas longas, nunca compartilhe acessos e ative a verificação em duas etapas.'),
  (7,  3, 2, 'LINK',  'Como reconhecer um golpe', 'https://exemplo.com/seguranca/golpes'),
  (11, 4, 1, 'TEXT',  'Por que ouvir', 'Ouvir bem evita retrabalho e mal-entendidos. Antes de responder, confirme o que entendeu.'),
  (12, 4, 2, 'LINK',  'Perguntas abertas', 'https://exemplo.com/artigo-perguntas-abertas'),
  (13, 4, 3, 'VIDEO', 'Escuta ativa', 'https://www.youtube.com/embed/dQw4w9WgXcQ'),
  (14, 5, 1, 'TEXT',  'O que é um bom feedback', 'Feedback bom é específico, fala do comportamento e não da pessoa, e vem com uma sugestão.'),
  (15, 5, 2, 'TEXT',  'Como receber feedback', 'Ouça até o fim, pergunte para entender e agradeça. Você não precisa concordar na hora.');

INSERT INTO quiz_questions (id, course_id, position, statement, options, correct_option) VALUES
  (1,  1, 1, 'Onde a Premiersoft nasceu?', JSON_ARRAY('Blumenau', 'Curitiba', 'Florianópolis'), 0),
  (2,  1, 2, 'Onde você encontra o mapa das áreas?', JSON_ARRAY('No e-mail de boas-vindas', 'No curso "Conheça a Premiersoft"', 'Com o financeiro'), 1),
  (3,  2, 1, 'Uma denúncia pode ser anônima?', JSON_ARRAY('Sim', 'Não', 'Só com autorização do gestor'), 0),
  (4,  2, 2, 'O código de conduta vale para quem?', JSON_ARRAY('Só para gestores', 'Para todas as pessoas da empresa', 'Só para quem atende clientes'), 1),
  (5,  3, 1, 'O que fazer com a sua senha?', JSON_ARRAY('Compartilhar com o time', 'Anotar num papel na mesa', 'Nunca compartilhar'), 2),
  (6,  3, 2, 'Um e-mail pede seus dados com urgência. O que fazer?', JSON_ARRAY('Responder rápido', 'Desconfiar e avisar a TI', 'Encaminhar para colegas'), 1),
  (21, 4, 1, 'O que é escuta ativa?', JSON_ARRAY('Ouvir enquanto prepara a resposta', 'Ouvir com atenção e confirmar o que entendeu', 'Anotar tudo o que a pessoa fala'), 1),
  (22, 4, 2, 'Qual destas é uma pergunta aberta?', JSON_ARRAY('Você terminou a tarefa?', 'Como foi a reunião com o cliente?', 'A entrega é amanhã?'), 1),
  (23, 4, 3, 'O que fazer antes de responder a uma dúvida?', JSON_ARRAY('Confirmar o que entendeu', 'Responder o mais rápido possível', 'Mudar de assunto'), 0),
  (24, 4, 4, 'Para que servem as perguntas abertas?', JSON_ARRAY('Encerrar a conversa', 'Fazer a pessoa explicar com as próprias palavras', 'Pedir sim ou não'), 1),
  (7,  5, 1, 'Um bom feedback fala sobre...', JSON_ARRAY('A personalidade da pessoa', 'Um comportamento específico', 'O que os outros acham'), 1),
  (8,  5, 2, 'Ao receber um feedback, o primeiro passo é...', JSON_ARRAY('Ouvir até o fim', 'Se defender', 'Mudar de assunto'), 0);

-- -----------------------------------------------------------------------------
-- Trilhas
-- -----------------------------------------------------------------------------
INSERT INTO paths (id, title, description, open, onboarding, due_days) VALUES
  (1, 'Primeiros passos', 'Tudo o que você precisa saber nas primeiras semanas.', FALSE, TRUE, 30),
  (2, 'Segurança da informação', 'Proteja os dados da empresa e dos clientes.', FALSE, FALSE, NULL),
  (3, 'Comunicação', 'Escuta ativa, perguntas abertas e conversas difíceis.', TRUE, FALSE, NULL),
  (4, 'Liderança 1', 'Primeiros passos para quem quer liderar.', TRUE, FALSE, NULL);

INSERT INTO path_courses (path_id, course_id, position) VALUES
  (1, 1, 1), (1, 2, 2),
  (2, 3, 1),
  (3, 4, 1),
  (4, 5, 1);

-- -----------------------------------------------------------------------------
-- Atribuições e progresso
--   Ana (1):    Primeiros passos em andamento (curso 1 concluído) e Comunicação
--               em andamento (módulos 11 e 12 vistos; falta "Escuta ativa")
--   Diego (4):  Segurança da informação atrasada (prazo 07/12; 1 módulo visto)
--   Rafael (5): Comunicação concluída
--   Bruno (2):  Primeiros passos (2023) e Liderança 1 (2024) concluídas
-- A Júlia (9) recebe o onboarding na hora do cadastro, pela API (RF33).
-- -----------------------------------------------------------------------------
INSERT INTO assignments (user_id, path_id, mandatory, due_date, origin, assigned_at) VALUES
  (1, 1, TRUE,  '2026-12-31', 'AUTO', '2026-12-01 09:00:00'),
  (1, 3, FALSE, NULL,         'SELF', '2026-12-03 14:20:00'),
  (4, 2, TRUE,  '2026-12-07', 'RH',   '2026-11-23 10:00:00'),
  (5, 3, FALSE, NULL,         'SELF', '2026-11-10 08:45:00'),
  (2, 1, TRUE,  '2023-03-31', 'AUTO', '2023-03-01 09:00:00'),
  (2, 4, FALSE, NULL,         'SELF', '2024-05-20 13:00:00');

INSERT INTO module_progress (user_id, module_id, completed_at) VALUES
  (1, 1,  '2026-12-01 10:10:00'), (1, 2, '2026-12-01 10:30:00'), (1, 3, '2026-12-02 09:15:00'),
  (1, 11, '2026-12-04 16:00:00'), (1, 12, '2026-12-08 11:20:00'),
  (4, 6,  '2026-11-25 15:40:00'),
  (5, 11, '2026-11-11 09:00:00'), (5, 12, '2026-11-12 09:30:00'), (5, 13, '2026-11-13 10:00:00'),
  (2, 1,  '2023-03-02 10:00:00'), (2, 2, '2023-03-02 10:30:00'), (2, 3, '2023-03-03 09:00:00'),
  (2, 4,  '2023-03-10 14:00:00'), (2, 5, '2023-03-10 14:30:00'),
  (2, 14, '2024-06-03 09:00:00'), (2, 15, '2024-06-10 09:00:00');

INSERT INTO quiz_attempts (user_id, course_id, score, passed, created_at) VALUES
  (1, 1, 100, TRUE,  '2026-12-02 09:30:00'),
  (5, 4,  50, FALSE, '2026-11-13 10:10:00'),
  (5, 4, 100, TRUE,  '2026-11-13 10:25:00'),
  (2, 1, 100, TRUE,  '2023-03-03 09:20:00'),
  (2, 2, 100, TRUE,  '2023-03-20 15:00:00'),
  (2, 5, 100, TRUE,  '2024-06-11 10:00:00');

INSERT INTO course_completions (user_id, course_id, completed_at) VALUES
  (1, 1, '2026-12-02 09:30:00'),
  (5, 4, '2026-11-13 10:25:00'),
  (2, 1, '2023-03-03 09:20:00'),
  (2, 2, '2023-03-20 15:00:00'),
  (2, 5, '2024-06-11 10:00:00');

-- -----------------------------------------------------------------------------
-- Cultura (sem formulário no MVP)
-- -----------------------------------------------------------------------------
INSERT INTO culture_items (id, kind, title, body, file_url, position, created_at) VALUES
  (1, 'VALUE',  'Cliente no centro', 'Toda decisão começa pelo que o cliente precisa.', NULL, 1, '2026-01-10 09:00:00'),
  (2, 'POLICY', 'Política de home office', 'Quem pode, como combinar os dias e o que a empresa oferece.',
      'https://exemplo.com/politicas/home-office.pdf', 1, '2026-12-08 10:00:00'),
  (3, 'VALUE',  'Transparência', 'Falamos abertamente sobre erros e aprendizados.', NULL, 2, '2026-01-10 09:00:00'),
  (4, 'VALUE',  'Aprender sempre', 'Todo mundo ensina e todo mundo aprende.', NULL, 3, '2026-01-10 09:00:00'),
  (5, 'POLICY', 'Código de conduta', 'Como agimos com colegas, clientes e parceiros.',
      'https://exemplo.com/politicas/codigo-de-conduta.pdf', 2, '2026-03-02 09:00:00');

-- -----------------------------------------------------------------------------
-- Notícias, agenda, humor e sugestões
-- -----------------------------------------------------------------------------
INSERT INTO news (id, title, body, team_id, author_id, published_at) VALUES
  (1, 'Boas-vindas aos novos colegas', 'Neste mês chegaram pessoas novas no Produto. Dê as boas-vindas!', NULL, 3, '2026-12-07 08:30:00'),
  (4, 'Retrospectiva da sprint na sexta', 'Sexta às 16h, na sala grande.', 1, 3, '2026-12-07 11:00:00'),
  (2, 'Atualização da política de home office', 'A política foi atualizada. Veja os detalhes em Cultura.', NULL, 3, '2026-12-08 16:30:00'),
  (3, 'Novo programa de mentoria', 'A partir de janeiro, cada pessoa nova terá um padrinho para os primeiros 90 dias.', NULL, 3, '2026-12-09 09:00:00');

INSERT INTO events (id, title, starts_at, team_id) VALUES
  (1, 'Integração de novos',  '2026-12-07 09:00:00', NULL),
  (2, '1:1 com gestor',       '2026-12-09 14:00:00', 1),
  (3, 'Workshop de feedback', '2026-12-11 10:00:00', NULL);

-- Humor dos últimos dias no time Produto (média do gestor precisa de 3 respostas).
-- A Ana não registrou hoje: na demo ela registra ao vivo.
INSERT INTO moods (user_id, day, value) VALUES
  (1, '2026-12-08', 4), (1, '2026-12-09', 5), (1, '2026-12-10', 4),
  (4, '2026-12-08', 3), (4, '2026-12-09', 4), (4, '2026-12-10', 4),
  (5, '2026-12-09', 4), (5, '2026-12-10', 5),
  (2, '2026-12-10', 4);

INSERT INTO suggestions (id, protocol, text, anonymous, author_id, status, reply, replied_at, created_at) VALUES
  (10, 'NX-B2C6RW', 'Podíamos ter um canal para dúvidas de onboarding.', FALSE, 1, 'ANSWERED',
       'Ótima ideia! Criamos o canal #onboarding no chat da empresa.', '2026-12-05 10:00:00', '2026-12-03 15:00:00'),
  (11, 'NX-H4M8TZ', 'Seria bom ter os slides do workshop depois do evento.', FALSE, 4, 'OPEN', NULL, NULL, '2026-12-08 17:10:00'),
  (12, 'NX-7K2P9Q', 'Poderíamos ter uma sala silenciosa para foco.', TRUE, NULL, 'OPEN', NULL, NULL, '2026-12-09 11:42:00');
