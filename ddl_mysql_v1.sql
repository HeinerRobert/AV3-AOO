-- ============================================================================
-- Plataforma de Psicologia (AV3) - Função 2: Domínio e Persistência
-- Script DDL para MySQL 8.0.16 ou superior (o CHECK só é aplicado a partir daí).
--
-- Gerado a partir de `modelo_relacional_v3` (22 tabelas) e coerente com
-- `dicionario_de_dados_v2` e `mapeamento_objeto_relacional_v1`.
--
-- Cria 22 tabelas, 31 FKs e 20 CHECKs. Os testes estão em `ddl_mysql_v1_testes.sql`
-- (10 casos válidos e 20 violações recusadas).
--
-- Convenções de nome: pk implícita, fk_<tabela>_<ref>, uk_<tabela>_<coluna>,
-- ck_<tabela>_<regra>. Enumerações são VARCHAR com CHECK. BOOLEAN = TINYINT(1).
--
-- Política de exclusão: nada de negócio ou clínico é apagado. Todas as FKs usam
-- ON DELETE RESTRICT, exceto token_usuario (CASCADE).
--
-- O que o banco NÃO garante (fica na aplicação) está no fim do modelo relacional,
-- seção "Regras que o banco não garante". Todos os dados de exemplo são fictícios.
-- ============================================================================

CREATE DATABASE IF NOT EXISTS plataforma_psicologia
  CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE plataforma_psicologia;

-- ============================================================================
-- 1. Identidade e acesso
-- ============================================================================

CREATE TABLE usuario (
  id                INT          NOT NULL AUTO_INCREMENT,
  nome              VARCHAR(150) NOT NULL,
  email             VARCHAR(150) NOT NULL,
  identificador     VARCHAR(60)  NOT NULL,
  senha_hash        VARCHAR(255) NULL,
  status            VARCHAR(20)  NOT NULL DEFAULT 'PENDENTE_ATIVACAO',
  tentativas_falhas INT          NOT NULL DEFAULT 0,
  criado_em         DATETIME     NOT NULL,
  CONSTRAINT pk_usuario PRIMARY KEY (id),
  CONSTRAINT uk_usuario_email UNIQUE (email),
  CONSTRAINT uk_usuario_identificador UNIQUE (identificador),
  CONSTRAINT ck_usuario_status
    CHECK (status IN ('PENDENTE_ATIVACAO', 'ATIVO', 'BLOQUEADO')),
  CONSTRAINT ck_usuario_tentativas CHECK (tentativas_falhas >= 0),
  -- Senha só pode ser nula enquanto a conta está pendente de ativação.
  CONSTRAINT ck_usuario_senha
    CHECK (status = 'PENDENTE_ATIVACAO' OR senha_hash IS NOT NULL)
) ENGINE=InnoDB;

CREATE TABLE perfil (
  id    INT         NOT NULL AUTO_INCREMENT,
  nome  VARCHAR(50) NOT NULL,
  ativo BOOLEAN     NOT NULL DEFAULT TRUE,
  CONSTRAINT pk_perfil PRIMARY KEY (id),
  CONSTRAINT uk_perfil_nome UNIQUE (nome)
) ENGINE=InnoDB;

CREATE TABLE permissao (
  id        INT          NOT NULL AUTO_INCREMENT,
  operacao  VARCHAR(100) NOT NULL,
  descricao VARCHAR(255) NULL,
  CONSTRAINT pk_permissao PRIMARY KEY (id),
  CONSTRAINT uk_permissao_operacao UNIQUE (operacao)
) ENGINE=InnoDB;

-- N:N Usuario - Perfil
CREATE TABLE usuario_perfil (
  usuario_id INT NOT NULL,
  perfil_id  INT NOT NULL,
  CONSTRAINT pk_usuario_perfil PRIMARY KEY (usuario_id, perfil_id),
  CONSTRAINT fk_usuario_perfil_usuario FOREIGN KEY (usuario_id)
    REFERENCES usuario (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_usuario_perfil_perfil FOREIGN KEY (perfil_id)
    REFERENCES perfil (id) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB;

-- N:N Perfil - Permissao
CREATE TABLE perfil_permissao (
  perfil_id    INT NOT NULL,
  permissao_id INT NOT NULL,
  CONSTRAINT pk_perfil_permissao PRIMARY KEY (perfil_id, permissao_id),
  CONSTRAINT fk_perfil_permissao_perfil FOREIGN KEY (perfil_id)
    REFERENCES perfil (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_perfil_permissao_permissao FOREIGN KEY (permissao_id)
    REFERENCES permissao (id) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE sessao (
  id                  INT         NOT NULL AUTO_INCREMENT,
  usuario_id          INT         NOT NULL,
  inicio              DATETIME    NOT NULL,
  fim                 DATETIME    NULL,
  motivo_encerramento VARCHAR(20) NULL,
  CONSTRAINT pk_sessao PRIMARY KEY (id),
  CONSTRAINT fk_sessao_usuario FOREIGN KEY (usuario_id)
    REFERENCES usuario (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT ck_sessao_fim CHECK (fim IS NULL OR fim >= inicio),
  CONSTRAINT ck_sessao_motivo
    CHECK (motivo_encerramento IN ('LOGOUT', 'INATIVIDADE'))
) ENGINE=InnoDB;

-- Único caso de ON DELETE CASCADE: dado de apoio, sem valor histórico.
CREATE TABLE token_usuario (
  id         INT          NOT NULL AUTO_INCREMENT,
  usuario_id INT          NOT NULL,
  tipo       VARCHAR(20)  NOT NULL,
  hash       VARCHAR(255) NOT NULL,
  expira_em  DATETIME     NOT NULL,
  usado_em   DATETIME     NULL,
  CONSTRAINT pk_token_usuario PRIMARY KEY (id),
  CONSTRAINT uk_token_usuario_hash UNIQUE (hash),
  CONSTRAINT fk_token_usuario_usuario FOREIGN KEY (usuario_id)
    REFERENCES usuario (id) ON DELETE CASCADE ON UPDATE RESTRICT,
  CONSTRAINT ck_token_usuario_tipo
    CHECK (tipo IN ('ATIVACAO', 'REDEFINICAO_SENHA'))
) ENGINE=InnoDB;

-- Imutável (RN-010): a conta da aplicação recebe só INSERT e SELECT (ver fim do script).
CREATE TABLE registro_auditoria (
  id                      INT          NOT NULL AUTO_INCREMENT,
  usuario_id              INT          NULL,
  identificador_informado VARCHAR(60)  NULL,
  data_hora               DATETIME     NOT NULL,
  acao                    VARCHAR(100) NOT NULL,
  entidade                VARCHAR(100) NOT NULL,
  entidade_id             INT          NULL,
  resultado               VARCHAR(20)  NOT NULL,
  CONSTRAINT pk_registro_auditoria PRIMARY KEY (id),
  CONSTRAINT fk_registro_auditoria_usuario FOREIGN KEY (usuario_id)
    REFERENCES usuario (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT ck_registro_auditoria_resultado
    CHECK (resultado IN ('SUCESSO', 'FALHA')),
  -- Todo evento registra "quem" (RN-011): o usuário ou o identificador digitado.
  CONSTRAINT ck_registro_auditoria_quem
    CHECK (usuario_id IS NOT NULL OR identificador_informado IS NOT NULL)
) ENGINE=InnoDB;

-- ============================================================================
-- 2. Pessoas
-- ============================================================================

-- Subclasse de usuario (tabela por subclasse): PK = FK.
CREATE TABLE psicologo (
  usuario_id            INT          NOT NULL,
  registro_profissional VARCHAR(30)  NOT NULL,
  descricao             VARCHAR(500) NULL,
  contato               VARCHAR(150) NULL,
  ativo                 BOOLEAN      NOT NULL DEFAULT TRUE,
  CONSTRAINT pk_psicologo PRIMARY KEY (usuario_id),
  CONSTRAINT uk_psicologo_registro UNIQUE (registro_profissional),
  CONSTRAINT fk_psicologo_usuario FOREIGN KEY (usuario_id)
    REFERENCES usuario (id) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE cliente_paciente (
  id                  INT          NOT NULL AUTO_INCREMENT,
  nome                VARCHAR(150) NOT NULL,
  documento           VARCHAR(20)  NOT NULL,
  data_nascimento     DATE         NOT NULL,
  contato             VARCHAR(150) NULL,
  responsavel_nome    VARCHAR(150) NULL,
  responsavel_contato VARCHAR(150) NULL,
  situacao            VARCHAR(10)  NOT NULL DEFAULT 'ATIVO',
  usuario_id          INT          NULL,
  CONSTRAINT pk_cliente_paciente PRIMARY KEY (id),
  CONSTRAINT uk_cliente_paciente_documento UNIQUE (documento),
  CONSTRAINT uk_cliente_paciente_usuario UNIQUE (usuario_id),
  CONSTRAINT fk_cliente_paciente_usuario FOREIGN KEY (usuario_id)
    REFERENCES usuario (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT ck_cliente_paciente_situacao CHECK (situacao IN ('ATIVO', 'INATIVO'))
  -- Menor de 18 anos exige responsavel_nome (RN-023): depende da data atual,
  -- que o MySQL não aceita em CHECK. Regra da aplicação.
) ENGINE=InnoDB;

CREATE TABLE area_atuacao (
  id    INT         NOT NULL AUTO_INCREMENT,
  nome  VARCHAR(80) NOT NULL,
  ativa BOOLEAN     NOT NULL DEFAULT TRUE,
  CONSTRAINT pk_area_atuacao PRIMARY KEY (id),
  CONSTRAINT uk_area_atuacao_nome UNIQUE (nome)
) ENGINE=InnoDB;

-- N:N Psicologo - AreaAtuacao
CREATE TABLE psicologo_area (
  psicologo_id INT NOT NULL,
  area_id      INT NOT NULL,
  CONSTRAINT pk_psicologo_area PRIMARY KEY (psicologo_id, area_id),
  CONSTRAINT fk_psicologo_area_psicologo FOREIGN KEY (psicologo_id)
    REFERENCES psicologo (usuario_id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_psicologo_area_area FOREIGN KEY (area_id)
    REFERENCES area_atuacao (id) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE vinculo (
  id           INT         NOT NULL AUTO_INCREMENT,
  psicologo_id INT         NOT NULL,
  cliente_id   INT         NOT NULL,
  data_inicio  DATE        NOT NULL,
  data_fim     DATE        NULL,
  -- Motivo do encerramento (RF-025): obrigatório se ENCERRADO.
  motivo_encerramento VARCHAR(255) NULL,
  situacao     VARCHAR(10) NOT NULL DEFAULT 'ATIVO',
  -- Coluna gerada: 1 se ATIVO, senão NULL (derivada; existe só para o índice abaixo).
  ativo_flag   TINYINT GENERATED ALWAYS AS (IF(situacao = 'ATIVO', 1, NULL)) STORED,
  CONSTRAINT pk_vinculo PRIMARY KEY (id),
  CONSTRAINT fk_vinculo_psicologo FOREIGN KEY (psicologo_id)
    REFERENCES psicologo (usuario_id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_vinculo_cliente FOREIGN KEY (cliente_id)
    REFERENCES cliente_paciente (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  -- No máximo um Vínculo ativo por par (RN-017); o MySQL aceita vários NULL em UNIQUE.
  CONSTRAINT uk_vinculo_par_ativo UNIQUE (psicologo_id, cliente_id, ativo_flag),
  -- Necessário para a FK composta de agendamento.
  CONSTRAINT uk_vinculo_id_par UNIQUE (id, psicologo_id, cliente_id),
  CONSTRAINT ck_vinculo_situacao CHECK (situacao IN ('ATIVO', 'ENCERRADO')),
  CONSTRAINT ck_vinculo_datas CHECK (data_fim IS NULL OR data_fim >= data_inicio),
  CONSTRAINT ck_vinculo_situacao_fim CHECK (
    (situacao = 'ATIVO' AND data_fim IS NULL)
    OR (situacao = 'ENCERRADO' AND data_fim IS NOT NULL)),
  CONSTRAINT ck_vinculo_motivo CHECK (
    (situacao = 'ATIVO' AND motivo_encerramento IS NULL)
    OR (situacao = 'ENCERRADO' AND motivo_encerramento IS NOT NULL))
) ENGINE=InnoDB;

-- ============================================================================
-- 3. Agenda
-- ============================================================================

-- Intervalo de data e hora (RF-035). Remoção lógica: ativa = FALSE (RN-034).
CREATE TABLE disponibilidade (
  id           INT      NOT NULL AUTO_INCREMENT,
  psicologo_id INT      NOT NULL,
  inicio       DATETIME NOT NULL,
  fim          DATETIME NOT NULL,
  ativa        BOOLEAN  NOT NULL DEFAULT TRUE,
  CONSTRAINT pk_disponibilidade PRIMARY KEY (id),
  CONSTRAINT fk_disponibilidade_psicologo FOREIGN KEY (psicologo_id)
    REFERENCES psicologo (usuario_id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  -- Necessário para a FK composta de agendamento.
  CONSTRAINT uk_disponibilidade_id_psicologo UNIQUE (id, psicologo_id),
  CONSTRAINT ck_disponibilidade_intervalo CHECK (fim > inicio)
) ENGINE=InnoDB;

CREATE TABLE agendamento (
  id                  INT          NOT NULL AUTO_INCREMENT,
  psicologo_id        INT          NOT NULL,
  cliente_id          INT          NOT NULL,
  vinculo_id          INT          NOT NULL,
  disponibilidade_id  INT          NOT NULL,
  data_hora_inicio    DATETIME     NOT NULL,
  data_hora_fim       DATETIME     NOT NULL,
  situacao            VARCHAR(12)  NOT NULL DEFAULT 'AGENDADO',
  motivo_cancelamento VARCHAR(255) NULL,
  cancelado_por_id    INT          NULL,
  cancelado_em        DATETIME     NULL,
  -- Colunas geradas: o id vale só enquanto o Agendamento não está cancelado
  -- (derivadas; existem só para os índices UNIQUE de mesmo início).
  psicologo_id_ativo  INT GENERATED ALWAYS AS
    (IF(situacao <> 'CANCELADO', psicologo_id, NULL)) STORED,
  cliente_id_ativo    INT GENERATED ALWAYS AS
    (IF(situacao <> 'CANCELADO', cliente_id, NULL)) STORED,
  CONSTRAINT pk_agendamento PRIMARY KEY (id),
  CONSTRAINT fk_agendamento_psicologo FOREIGN KEY (psicologo_id)
    REFERENCES psicologo (usuario_id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_agendamento_cliente FOREIGN KEY (cliente_id)
    REFERENCES cliente_paciente (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  -- FK composta: a Disponibilidade é do mesmo Psicólogo (RN-029).
  -- Cobre também a existência de disponibilidade_id.
  CONSTRAINT fk_agendamento_disponibilidade
    FOREIGN KEY (disponibilidade_id, psicologo_id)
    REFERENCES disponibilidade (id, psicologo_id)
    ON DELETE RESTRICT ON UPDATE RESTRICT,
  -- FK composta: o Vínculo é do mesmo par Psicólogo/Cliente (RN-031).
  -- Não verifica se o Vínculo está ATIVO (regra da aplicação).
  CONSTRAINT fk_agendamento_vinculo
    FOREIGN KEY (vinculo_id, psicologo_id, cliente_id)
    REFERENCES vinculo (id, psicologo_id, cliente_id)
    ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_agendamento_cancelado_por FOREIGN KEY (cancelado_por_id)
    REFERENCES usuario (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  -- Necessário para a FK composta de atendimento.
  CONSTRAINT uk_agendamento_id_par UNIQUE (id, psicologo_id, cliente_id),
  -- Um só Agendamento não cancelado por horário de início, por Psicólogo e por
  -- Cliente (RNF-012, RN-030). Sobreposição de intervalos fica na aplicação.
  CONSTRAINT uk_agendamento_psicologo_inicio UNIQUE (psicologo_id_ativo, data_hora_inicio),
  CONSTRAINT uk_agendamento_cliente_inicio UNIQUE (cliente_id_ativo, data_hora_inicio),
  CONSTRAINT ck_agendamento_situacao CHECK (
    situacao IN ('AGENDADO', 'CONFIRMADO', 'CANCELADO', 'REALIZADO', 'FALTOU')),
  CONSTRAINT ck_agendamento_intervalo CHECK (data_hora_fim > data_hora_inicio),
  -- Cancelamento exige motivo, quem cancelou e quando (RN-032).
  CONSTRAINT ck_agendamento_cancelamento CHECK (
    situacao <> 'CANCELADO'
    OR (motivo_cancelamento IS NOT NULL
        AND cancelado_por_id IS NOT NULL
        AND cancelado_em IS NOT NULL))
) ENGINE=InnoDB;

-- ============================================================================
-- 4. Atendimento e inovação (DEC-01)
-- ============================================================================

CREATE TABLE tipo_atendimento (
  id      INT         NOT NULL AUTO_INCREMENT,
  area_id INT         NOT NULL,
  nome    VARCHAR(80) NOT NULL,
  ativo   BOOLEAN     NOT NULL DEFAULT TRUE,
  CONSTRAINT pk_tipo_atendimento PRIMARY KEY (id),
  CONSTRAINT fk_tipo_atendimento_area FOREIGN KEY (area_id)
    REFERENCES area_atuacao (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT uk_tipo_atendimento_area_nome UNIQUE (area_id, nome)
) ENGINE=InnoDB;

-- Alterar os Campos cria nova linha com versao + 1 (RF-056, RN-046).
CREATE TABLE modelo_registro (
  id      INT          NOT NULL AUTO_INCREMENT,
  area_id INT          NOT NULL,
  nome    VARCHAR(100) NOT NULL,
  versao  INT          NOT NULL DEFAULT 1,
  ativo   BOOLEAN      NOT NULL DEFAULT TRUE,
  CONSTRAINT pk_modelo_registro PRIMARY KEY (id),
  CONSTRAINT fk_modelo_registro_area FOREIGN KEY (area_id)
    REFERENCES area_atuacao (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT uk_modelo_registro_versao UNIQUE (area_id, nome, versao),
  CONSTRAINT ck_modelo_registro_versao CHECK (versao >= 1)
) ENGINE=InnoDB;

CREATE TABLE campo_modelo (
  id            INT          NOT NULL AUTO_INCREMENT,
  modelo_id     INT          NOT NULL,
  nome          VARCHAR(100) NOT NULL,
  tipo          VARCHAR(12)  NOT NULL,
  obrigatorio   BOOLEAN      NOT NULL DEFAULT FALSE,
  -- Se a classificação não for definida, vale RESTRITO (RN-044).
  classificacao VARCHAR(15)  NOT NULL DEFAULT 'RESTRITO',
  ordem         INT          NOT NULL,
  CONSTRAINT pk_campo_modelo PRIMARY KEY (id),
  CONSTRAINT fk_campo_modelo_modelo FOREIGN KEY (modelo_id)
    REFERENCES modelo_registro (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT uk_campo_modelo_nome UNIQUE (modelo_id, nome),
  CONSTRAINT ck_campo_modelo_tipo CHECK (
    tipo IN ('TEXTO_CURTO', 'TEXTO_LONGO', 'NUMERO', 'DATA', 'BOOLEANO', 'LISTA')),
  CONSTRAINT ck_campo_modelo_classificacao
    CHECK (classificacao IN ('ADMINISTRATIVO', 'RESTRITO'))
) ENGINE=InnoDB;

-- Opções de um Campo do tipo LISTA.
CREATE TABLE opcao_campo (
  id       INT          NOT NULL AUTO_INCREMENT,
  campo_id INT          NOT NULL,
  valor    VARCHAR(100) NOT NULL,
  ordem    INT          NOT NULL,
  CONSTRAINT pk_opcao_campo PRIMARY KEY (id),
  CONSTRAINT fk_opcao_campo_campo FOREIGN KEY (campo_id)
    REFERENCES campo_modelo (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT uk_opcao_campo_valor UNIQUE (campo_id, valor)
) ENGINE=InnoDB;

-- agendamento_id é opcional: o Atendimento pode existir sem Agendamento.
CREATE TABLE atendimento (
  id                  INT      NOT NULL AUTO_INCREMENT,
  agendamento_id      INT      NULL,
  psicologo_id        INT      NOT NULL,
  cliente_id          INT      NOT NULL,
  tipo_atendimento_id INT      NOT NULL,
  data_hora           DATETIME NOT NULL,
  CONSTRAINT pk_atendimento PRIMARY KEY (id),
  -- Cada Agendamento origina no máximo um Atendimento (vários NULL são aceitos).
  CONSTRAINT uk_atendimento_agendamento UNIQUE (agendamento_id),
  CONSTRAINT fk_atendimento_psicologo FOREIGN KEY (psicologo_id)
    REFERENCES psicologo (usuario_id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_atendimento_cliente FOREIGN KEY (cliente_id)
    REFERENCES cliente_paciente (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_atendimento_tipo FOREIGN KEY (tipo_atendimento_id)
    REFERENCES tipo_atendimento (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  -- FK composta: com Agendamento de origem, Psicólogo e Cliente coincidem.
  -- Com agendamento_id NULL, o InnoDB não verifica esta FK.
  CONSTRAINT fk_atendimento_agendamento
    FOREIGN KEY (agendamento_id, psicologo_id, cliente_id)
    REFERENCES agendamento (id, psicologo_id, cliente_id)
    ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE registro_atendimento (
  id             INT      NOT NULL AUTO_INCREMENT,
  atendimento_id INT      NOT NULL,
  modelo_id      INT      NOT NULL,
  data_hora      DATETIME NOT NULL,
  CONSTRAINT pk_registro_atendimento PRIMARY KEY (id),
  CONSTRAINT fk_registro_atendimento_atendimento FOREIGN KEY (atendimento_id)
    REFERENCES atendimento (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  -- Preserva a versão do Modelo com que o Registro foi criado (RN-046).
  CONSTRAINT fk_registro_atendimento_modelo FOREIGN KEY (modelo_id)
    REFERENCES modelo_registro (id) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE valor_campo (
  registro_id     INT     NOT NULL,
  campo_id        INT     NOT NULL,
  valor           TEXT    NULL,
  -- Valor que o Psicólogo decidiu mostrar ao Cliente/paciente (RN-041, RF-051).
  disponibilizado BOOLEAN NOT NULL DEFAULT FALSE,
  CONSTRAINT pk_valor_campo PRIMARY KEY (registro_id, campo_id),
  CONSTRAINT fk_valor_campo_registro FOREIGN KEY (registro_id)
    REFERENCES registro_atendimento (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_valor_campo_campo FOREIGN KEY (campo_id)
    REFERENCES campo_modelo (id) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB;

-- ============================================================================
-- Permissões (exemplo, comentado): a auditoria é imutável (RN-010)
-- ============================================================================
-- CREATE USER 'app_plataforma'@'%' IDENTIFIED BY '<definir-senha>';
-- GRANT SELECT, INSERT, UPDATE ON plataforma_psicologia.* TO 'app_plataforma'@'%';
-- REVOKE UPDATE ON plataforma_psicologia.registro_auditoria FROM 'app_plataforma'@'%';
--   (se o REVOKE de tabela falhar, conceda por tabela: SELECT, INSERT na auditoria
--    e SELECT, INSERT, UPDATE nas demais; DELETE não é concedido em nenhuma tabela,
--    exceto token_usuario.)
-- GRANT DELETE ON plataforma_psicologia.token_usuario TO 'app_plataforma'@'%';
