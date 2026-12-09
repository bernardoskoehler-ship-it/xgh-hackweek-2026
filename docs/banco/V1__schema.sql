-- =====================================================================
-- Nexus · esquema do banco (MySQL 8.0)
-- Referência para o back-end. O Gabriel copia este arquivo para
-- backend/src/main/resources/db/migration/V1__schema.sql (Flyway).
-- Convenções: tabelas e colunas em snake_case (inglês), id BIGINT
-- auto incremento, utf8mb4, datas em DATE e DATETIME (horário de Brasília).
-- No JSON da API os nomes viram camelCase (ex.: manager_id -> managerId).
-- =====================================================================

SET NAMES utf8mb4;

-- ---------------------------------------------------------------------
-- Estrutura da empresa
-- ---------------------------------------------------------------------
CREATE TABLE units (
  id   BIGINT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(100) NOT NULL UNIQUE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE positions (
  id               BIGINT AUTO_INCREMENT PRIMARY KEY,
  name             VARCHAR(100) NOT NULL UNIQUE,
  next_position_id BIGINT NULL,                       -- próximo cargo (carreira, P3)
  CONSTRAINT fk_positions_next FOREIGN KEY (next_position_id) REFERENCES positions(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE teams (
  id   BIGINT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(100) NOT NULL UNIQUE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- ---------------------------------------------------------------------
-- Pessoas
-- ---------------------------------------------------------------------
CREATE TABLE users (
  id             BIGINT AUTO_INCREMENT PRIMARY KEY,
  name           VARCHAR(150) NOT NULL,
  email          VARCHAR(150) NOT NULL UNIQUE,         -- RN01: e-mail único
  password_hash  VARCHAR(100) NOT NULL,                -- bcrypt (RNF10); nunca volta na API
  role           VARCHAR(20)  NOT NULL DEFAULT 'COLABORADOR',
  position_id    BIGINT NOT NULL,
  unit_id        BIGINT NOT NULL,
  manager_id     BIGINT NULL,                          -- RN03: no máximo um gestor direto
  buddy_id       BIGINT NULL,                          -- padrinho (bloco "contacts" da home)
  admission_date DATE   NOT NULL,
  birth_date     DATE   NULL,
  education      VARCHAR(500) NULL,
  show_education BOOLEAN NOT NULL DEFAULT FALSE,       -- RN13: formação só se a pessoa quiser
  active         BOOLEAN NOT NULL DEFAULT TRUE,        -- RN02: inativar, nunca excluir
  created_at     DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at     DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT ck_users_role CHECK (role IN ('COLABORADOR', 'GESTOR', 'RH')),
  CONSTRAINT fk_users_position FOREIGN KEY (position_id) REFERENCES positions(id),
  CONSTRAINT fk_users_unit     FOREIGN KEY (unit_id)     REFERENCES units(id),
  CONSTRAINT fk_users_manager  FOREIGN KEY (manager_id)  REFERENCES users(id),
  CONSTRAINT fk_users_buddy    FOREIGN KEY (buddy_id)    REFERENCES users(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
-- RN04 (hierarquia sem ciclos, inclusive ser gestor de si mesmo) é conferida no service antes de salvar o manager_id:
-- sobe a cadeia de gestores a partir do novo gestor; se encontrar a própria pessoa, responde 409 HIERARCHY_CYCLE.

CREATE TABLE team_members (
  team_id BIGINT NOT NULL,
  user_id BIGINT NOT NULL,
  PRIMARY KEY (team_id, user_id),
  CONSTRAINT fk_tm_team FOREIGN KEY (team_id) REFERENCES teams(id),
  CONSTRAINT fk_tm_user FOREIGN KEY (user_id) REFERENCES users(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE responsibilities (
  id          BIGINT AUTO_INCREMENT PRIMARY KEY,
  user_id     BIGINT NOT NULL,
  description VARCHAR(255) NOT NULL,
  position    INT NOT NULL DEFAULT 0,                  -- ordem na tela
  CONSTRAINT fk_resp_user FOREIGN KEY (user_id) REFERENCES users(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- ---------------------------------------------------------------------
-- Capacitação: cursos, trilhas e progresso
-- ---------------------------------------------------------------------
CREATE TABLE courses (
  id          BIGINT AUTO_INCREMENT PRIMARY KEY,
  title       VARCHAR(150) NOT NULL,
  description VARCHAR(1000) NULL,
  min_score   INT NOT NULL DEFAULT 70,                 -- nota mínima do quiz, 0 a 100
  CONSTRAINT ck_courses_min_score CHECK (min_score BETWEEN 0 AND 100)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE course_modules (
  id        BIGINT AUTO_INCREMENT PRIMARY KEY,
  course_id BIGINT NOT NULL,
  position  INT NOT NULL,                              -- ordem dentro do curso, começa em 1
  type      VARCHAR(10) NOT NULL,
  title     VARCHAR(150) NOT NULL,
  content   TEXT NOT NULL,                             -- texto, URL do link ou URL do vídeo incorporado
  CONSTRAINT ck_modules_type CHECK (type IN ('TEXT', 'LINK', 'VIDEO')),
  CONSTRAINT uq_modules_order UNIQUE (course_id, position),
  CONSTRAINT fk_modules_course FOREIGN KEY (course_id) REFERENCES courses(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE quiz_questions (
  id             BIGINT AUTO_INCREMENT PRIMARY KEY,
  course_id      BIGINT NOT NULL,
  position       INT NOT NULL,
  statement      VARCHAR(500) NOT NULL,
  options        JSON NOT NULL,                        -- ["Opção A", "Opção B", ...]
  correct_option INT NOT NULL,                         -- índice (0..n-1); nunca volta na API
  CONSTRAINT fk_questions_course FOREIGN KEY (course_id) REFERENCES courses(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE paths (
  id          BIGINT AUTO_INCREMENT PRIMARY KEY,
  title       VARCHAR(150) NOT NULL,
  description VARCHAR(1000) NULL,
  open        BOOLEAN NOT NULL DEFAULT FALSE,          -- aparece no catálogo para inscrição livre
  onboarding  BOOLEAN NOT NULL DEFAULT FALSE,          -- RF33: atribuída automaticamente no cadastro
  due_days    INT NULL                                 -- prazo padrão em dias (usado no onboarding)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE path_courses (
  path_id   BIGINT NOT NULL,
  course_id BIGINT NOT NULL,
  position  INT NOT NULL,
  PRIMARY KEY (path_id, course_id),
  CONSTRAINT fk_pc_path   FOREIGN KEY (path_id)   REFERENCES paths(id),
  CONSTRAINT fk_pc_course FOREIGN KEY (course_id) REFERENCES courses(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE position_paths (                         -- trilhas exigidas para chegar ao cargo (carreira, P3)
  position_id BIGINT NOT NULL,
  path_id     BIGINT NOT NULL,
  PRIMARY KEY (position_id, path_id),
  CONSTRAINT fk_pp_position FOREIGN KEY (position_id) REFERENCES positions(id),
  CONSTRAINT fk_pp_path     FOREIGN KEY (path_id)     REFERENCES paths(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE assignments (
  id          BIGINT AUTO_INCREMENT PRIMARY KEY,
  user_id     BIGINT NOT NULL,
  path_id     BIGINT NOT NULL,
  mandatory   BOOLEAN NOT NULL,                        -- RN42: inscrição própria = false, sem prazo
  due_date    DATE NULL,
  origin      VARCHAR(10) NOT NULL,
  assigned_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT ck_assign_origin CHECK (origin IN ('AUTO', 'RH', 'SELF')),
  CONSTRAINT uq_assign UNIQUE (user_id, path_id),      -- 409 ALREADY_ENROLLED
  CONSTRAINT fk_assign_user FOREIGN KEY (user_id) REFERENCES users(id),
  CONSTRAINT fk_assign_path FOREIGN KEY (path_id) REFERENCES paths(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
-- O status da trilha (NOT_STARTED, IN_PROGRESS, COMPLETED, OVERDUE) não é gravado: é calculado.
-- COMPLETED: todos os cursos da trilha estão em course_completions.
-- OVERDUE: obrigatória, não concluída e due_date < hoje (RN37).
-- IN_PROGRESS: pelo menos um módulo visto. NOT_STARTED: nenhum módulo visto.

CREATE TABLE module_progress (
  user_id      BIGINT NOT NULL,
  module_id    BIGINT NOT NULL,
  completed_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (user_id, module_id),
  CONSTRAINT fk_mp_user   FOREIGN KEY (user_id)   REFERENCES users(id),
  CONSTRAINT fk_mp_module FOREIGN KEY (module_id) REFERENCES course_modules(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE quiz_attempts (
  id         BIGINT AUTO_INCREMENT PRIMARY KEY,
  user_id    BIGINT NOT NULL,
  course_id  BIGINT NOT NULL,
  score      INT NOT NULL,                             -- 0 a 100; só o colaborador vê (RN17 a RN20)
  passed     BOOLEAN NOT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_qa_user   FOREIGN KEY (user_id)   REFERENCES users(id),
  CONSTRAINT fk_qa_course FOREIGN KEY (course_id) REFERENCES courses(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE course_completions (
  user_id      BIGINT NOT NULL,
  course_id    BIGINT NOT NULL,
  completed_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (user_id, course_id),
  CONSTRAINT fk_cc_user   FOREIGN KEY (user_id)   REFERENCES users(id),
  CONSTRAINT fk_cc_course FOREIGN KEY (course_id) REFERENCES courses(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
-- RN33: gravada quando todos os módulos foram vistos E existe tentativa aprovada.
-- Conferida depois de POST /modules/{id}/complete e depois de POST /courses/{id}/quiz/attempts.

-- ---------------------------------------------------------------------
-- Comunicação e escuta
-- ---------------------------------------------------------------------
CREATE TABLE news (
  id           BIGINT AUTO_INCREMENT PRIMARY KEY,
  title        VARCHAR(150) NOT NULL,
  body         TEXT NOT NULL,
  team_id      BIGINT NULL,                            -- NULL = empresa toda
  author_id    BIGINT NOT NULL,
  published_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_news_team   FOREIGN KEY (team_id)   REFERENCES teams(id),
  CONSTRAINT fk_news_author FOREIGN KEY (author_id) REFERENCES users(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE moods (
  id      BIGINT AUTO_INCREMENT PRIMARY KEY,
  user_id BIGINT NOT NULL,
  day     DATE NOT NULL,
  value   TINYINT NOT NULL,                            -- 1 (😞) a 5 (😄)
  CONSTRAINT ck_moods_value CHECK (value BETWEEN 1 AND 5),
  CONSTRAINT uq_moods_day UNIQUE (user_id, day),       -- RN30: 409 MOOD_ALREADY_REGISTERED
  CONSTRAINT fk_moods_user FOREIGN KEY (user_id) REFERENCES users(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE suggestions (
  id         BIGINT AUTO_INCREMENT PRIMARY KEY,
  protocol   VARCHAR(12) NOT NULL UNIQUE,              -- ex.: NX-7K3P9Q, para acompanhar a resposta
  text       TEXT NOT NULL,
  anonymous  BOOLEAN NOT NULL,
  author_id  BIGINT NULL,                              -- RN31: NULL quando anônima, nem o RH sabe
  status     VARCHAR(10) NOT NULL DEFAULT 'OPEN',
  reply      TEXT NULL,
  replied_at DATETIME NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT ck_sugg_status CHECK (status IN ('OPEN', 'ANSWERED')),
  CONSTRAINT ck_sugg_anon CHECK (anonymous = FALSE OR author_id IS NULL),
  CONSTRAINT fk_sugg_author FOREIGN KEY (author_id) REFERENCES users(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE culture_items (
  id       BIGINT AUTO_INCREMENT PRIMARY KEY,
  kind     VARCHAR(10) NOT NULL,
  title    VARCHAR(150) NOT NULL,
  body     TEXT NOT NULL,
  file_url VARCHAR(500) NULL,                          -- documento para baixar (políticas)
  position INT NOT NULL DEFAULT 0,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,   -- política nova fica 7 dias nas pendências da home
  CONSTRAINT ck_culture_kind CHECK (kind IN ('VALUE', 'POLICY'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE events (
  id        BIGINT AUTO_INCREMENT PRIMARY KEY,
  title     VARCHAR(150) NOT NULL,
  starts_at DATETIME NOT NULL,
  team_id   BIGINT NULL,                               -- NULL = empresa toda; só dados de exemplo no MVP
  CONSTRAINT fk_events_team FOREIGN KEY (team_id) REFERENCES teams(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
