-- ============================================================================
-- Testes do ddl_mysql_v1.sql (Plataforma de Psicologia - AV3, Função 2)
-- Rode DEPOIS do DDL, num banco vazio. Todos os dados são fictícios (RN-043).
--
-- Cada bloco começa com "-- TESTE <id> | ESPERADO: ok" ou "-- TESTE <id> | ESPERADO: erro <código>".
-- Os blocos dependem dos anteriores (a ordem importa).
-- Para ler no mysql: mysql --force < ddl_mysql_v1_testes.sql
-- Códigos: 1062 = chave duplicada (UNIQUE), 1451 = FK ao apagar, 1452 = FK ao inserir,
--          3819 = CHECK violado.
-- ============================================================================
USE plataforma_psicologia;

-- ----------------------------------------------------------------------------
-- Cenário do diagrama de objetos (atendimento realizado a partir de um Agendamento)
-- ----------------------------------------------------------------------------

-- TESTE P01 | ESPERADO: ok | Usuários, Perfil e Psicólogo (herança por tabela própria)
INSERT INTO usuario (id, nome, email, identificador, senha_hash, status, criado_em) VALUES
  (1, 'Marina Costa', 'marina.costa@exemplo.test', 'marina.costa', 'hash-ficticio-1', 'ATIVO', '2026-11-01 09:00:00'),
  (2, 'Admin Exemplo', 'admin@exemplo.test', 'admin', 'hash-ficticio-2', 'ATIVO', '2026-11-01 09:00:00'),
  (3, 'Paulo Souza', 'paulo.souza@exemplo.test', 'paulo.souza', 'hash-ficticio-3', 'ATIVO', '2026-11-01 09:00:00');
INSERT INTO perfil (id, nome) VALUES (2, 'Psicólogo');
INSERT INTO usuario_perfil (usuario_id, perfil_id) VALUES (1, 2), (3, 2);
INSERT INTO psicologo (usuario_id, registro_profissional) VALUES
  (1, 'CRP 00/00001 fictício'), (3, 'CRP 00/00002 fictício');

-- TESTE P02 | ESPERADO: ok | Clientes, Área, Tipo de atendimento e Vínculos
INSERT INTO cliente_paciente (id, nome, documento, data_nascimento) VALUES
  (10, 'João Pereira', '000.000.000-00', '1990-05-14'),
  (11, 'Ana Lima', '000.000.000-01', '1985-03-02');
INSERT INTO area_atuacao (id, nome) VALUES (1, 'Psicologia clínica');
INSERT INTO psicologo_area (psicologo_id, area_id) VALUES (1, 1), (3, 1);
INSERT INTO tipo_atendimento (id, area_id, nome) VALUES (1, 1, 'Primeiro atendimento');
INSERT INTO vinculo (id, psicologo_id, cliente_id, data_inicio, situacao) VALUES
  (100, 1, 10, '2026-11-02', 'ATIVO'),
  (102, 1, 11, '2026-11-02', 'ATIVO'),
  (103, 3, 10, '2026-11-02', 'ATIVO');

-- TESTE P03 | ESPERADO: ok | Disponibilidades, Agendamento realizado e Atendimento de origem
INSERT INTO disponibilidade (id, psicologo_id, inicio, fim) VALUES
  (500, 1, '2026-11-10 14:00:00', '2026-11-10 18:00:00'),
  (501, 3, '2026-11-10 14:00:00', '2026-11-10 18:00:00');
INSERT INTO agendamento (id, psicologo_id, cliente_id, vinculo_id, disponibilidade_id,
                         data_hora_inicio, data_hora_fim, situacao) VALUES
  (1000, 1, 10, 100, 500, '2026-11-10 14:00:00', '2026-11-10 14:50:00', 'REALIZADO');
INSERT INTO atendimento (id, agendamento_id, psicologo_id, cliente_id, tipo_atendimento_id, data_hora)
  VALUES (2000, 1000, 1, 10, 1, '2026-11-10 14:00:00');

-- TESTE P04 | ESPERADO: ok | Modelo de registro (versão 2), Campos, Opções e valores
INSERT INTO modelo_registro (id, area_id, nome, versao) VALUES (7, 1, 'Registro clínico', 2);
INSERT INTO campo_modelo (id, modelo_id, nome, tipo, obrigatorio, classificacao, ordem) VALUES
  (71, 7, 'Queixa principal', 'TEXTO_LONGO', TRUE, 'RESTRITO', 1),
  (72, 7, 'Modalidade', 'LISTA', TRUE, 'ADMINISTRATIVO', 2),
  (73, 7, 'Duração em minutos', 'NUMERO', FALSE, 'ADMINISTRATIVO', 3);
INSERT INTO opcao_campo (id, campo_id, valor, ordem) VALUES
  (721, 72, 'Presencial', 1), (722, 72, 'Online', 2);
INSERT INTO registro_atendimento (id, atendimento_id, modelo_id, data_hora)
  VALUES (3000, 2000, 7, '2026-11-10 15:00:00');
INSERT INTO valor_campo (registro_id, campo_id, valor) VALUES
  (3000, 71, 'Texto fictício de exemplo'), (3000, 72, 'Presencial'), (3000, 73, '50');

-- TESTE P05 | ESPERADO: ok | Classificação omitida vale RESTRITO (RN-044)
INSERT INTO campo_modelo (id, modelo_id, nome, tipo, ordem) VALUES (74, 7, 'Observação', 'TEXTO_CURTO', 4);
SELECT IF(classificacao = 'RESTRITO', 'ok', 'FALHOU') AS default_restrito FROM campo_modelo WHERE id = 74;

-- TESTE P06 | ESPERADO: ok | Atendimento sem Agendamento (agendamento_id NULL, vários permitidos)
INSERT INTO atendimento (id, agendamento_id, psicologo_id, cliente_id, tipo_atendimento_id, data_hora) VALUES
  (2001, NULL, 1, 11, 1, '2026-11-12 10:00:00'),
  (2002, NULL, 1, 11, 1, '2026-11-13 10:00:00');

-- TESTE P07 | ESPERADO: ok | Vários Vínculos ENCERRADOS do mesmo par (histórico)
INSERT INTO vinculo (id, psicologo_id, cliente_id, data_inicio, data_fim, motivo_encerramento, situacao) VALUES
  (110, 1, 11, '2025-01-01', '2025-06-30', 'Fim do acompanhamento', 'ENCERRADO'),
  (111, 1, 11, '2025-07-01', '2025-12-31', 'Transferência', 'ENCERRADO');

-- TESTE P08 | ESPERADO: ok | Reagendar no mesmo horário depois de cancelar
INSERT INTO agendamento (id, psicologo_id, cliente_id, vinculo_id, disponibilidade_id,
                         data_hora_inicio, data_hora_fim) VALUES
  (1001, 1, 11, 102, 500, '2026-11-10 16:00:00', '2026-11-10 16:50:00');
UPDATE agendamento SET situacao = 'CANCELADO', motivo_cancelamento = 'Cliente pediu',
  cancelado_por_id = 2, cancelado_em = '2026-11-09 10:00:00' WHERE id = 1001;
INSERT INTO agendamento (id, psicologo_id, cliente_id, vinculo_id, disponibilidade_id,
                         data_hora_inicio, data_hora_fim) VALUES
  (1002, 1, 11, 102, 500, '2026-11-10 16:00:00', '2026-11-10 16:50:00');

-- TESTE P09 | ESPERADO: ok | Auditoria só com identificador (login de identificador inexistente)
INSERT INTO registro_auditoria (usuario_id, identificador_informado, data_hora, acao, entidade, resultado)
  VALUES (NULL, 'quem.nao.existe', '2026-11-10 08:00:00', 'LOGIN', 'usuario', 'FALHA');

-- TESTE P10 | ESPERADO: ok | Token apagado em cascata junto com o usuário (única exceção)
INSERT INTO usuario (id, nome, email, identificador, criado_em)
  VALUES (4, 'Temp Exemplo', 'temp@exemplo.test', 'temp', '2026-11-01 09:00:00');
INSERT INTO token_usuario (usuario_id, tipo, hash, expira_em) VALUES
  (4, 'ATIVACAO', 'hash-token-ficticio', '2026-11-03 09:00:00');
DELETE FROM usuario WHERE id = 4;
SELECT IF(COUNT(*) = 0, 'ok', 'FALHOU') AS token_apagado_em_cascata FROM token_usuario;

-- ----------------------------------------------------------------------------
-- Regras que o banco deve recusar
-- ----------------------------------------------------------------------------

-- TESTE N01 | ESPERADO: erro 1062 | Segundo Vínculo ATIVO do mesmo par (RN-017)
INSERT INTO vinculo (psicologo_id, cliente_id, data_inicio, situacao) VALUES (1, 10, '2026-11-20', 'ATIVO');

-- TESTE N02 | ESPERADO: erro 3819 | Vínculo ATIVO com data de fim
INSERT INTO vinculo (psicologo_id, cliente_id, data_inicio, data_fim, situacao)
  VALUES (3, 11, '2026-11-02', '2026-12-01', 'ATIVO');

-- TESTE N03 | ESPERADO: erro 1062 | Mesmo início para o mesmo Psicólogo, não cancelado (RNF-012)
INSERT INTO agendamento (psicologo_id, cliente_id, vinculo_id, disponibilidade_id,
                         data_hora_inicio, data_hora_fim)
  VALUES (1, 11, 102, 500, '2026-11-10 14:00:00', '2026-11-10 14:50:00');

-- TESTE N04 | ESPERADO: erro 1062 | Mesmo início para o mesmo Cliente com outro Psicólogo
INSERT INTO agendamento (psicologo_id, cliente_id, vinculo_id, disponibilidade_id,
                         data_hora_inicio, data_hora_fim)
  VALUES (3, 10, 103, 501, '2026-11-10 14:00:00', '2026-11-10 14:50:00');

-- TESTE N05 | ESPERADO: erro 3819 | Cancelar sem motivo, autor e data (RN-032)
UPDATE agendamento SET situacao = 'CANCELADO' WHERE id = 1002;

-- TESTE N06 | ESPERADO: erro 1452 | Disponibilidade de outro Psicólogo (RN-029)
INSERT INTO agendamento (psicologo_id, cliente_id, vinculo_id, disponibilidade_id,
                         data_hora_inicio, data_hora_fim)
  VALUES (1, 10, 100, 501, '2026-11-10 17:00:00', '2026-11-10 17:50:00');

-- TESTE N07 | ESPERADO: erro 1452 | Vínculo de outro par Psicólogo/Cliente (RN-031)
INSERT INTO agendamento (psicologo_id, cliente_id, vinculo_id, disponibilidade_id,
                         data_hora_inicio, data_hora_fim)
  VALUES (1, 11, 100, 500, '2026-11-10 17:00:00', '2026-11-10 17:50:00');

-- TESTE N08 | ESPERADO: erro 1452 | Atendimento com cliente diferente do Agendamento de origem
INSERT INTO atendimento (agendamento_id, psicologo_id, cliente_id, tipo_atendimento_id, data_hora)
  VALUES (1002, 1, 10, 1, '2026-11-10 16:00:00');

-- TESTE N09 | ESPERADO: erro 1062 | Segundo Atendimento para o mesmo Agendamento
INSERT INTO atendimento (agendamento_id, psicologo_id, cliente_id, tipo_atendimento_id, data_hora)
  VALUES (1000, 1, 10, 1, '2026-11-10 14:30:00');

-- TESTE N10 | ESPERADO: erro 3819 | Usuário ATIVO sem senha
INSERT INTO usuario (nome, email, identificador, status, criado_em)
  VALUES ('Sem Senha', 'semsenha@exemplo.test', 'semsenha', 'ATIVO', '2026-11-01 09:00:00');

-- TESTE N11 | ESPERADO: erro 3819 | Auditoria sem usuário e sem identificador (RN-011)
INSERT INTO registro_auditoria (usuario_id, identificador_informado, data_hora, acao, entidade, resultado)
  VALUES (NULL, NULL, '2026-11-10 08:00:00', 'LOGIN', 'usuario', 'FALHA');

-- TESTE N12 | ESPERADO: erro 3819 | Disponibilidade com fim antes do início
INSERT INTO disponibilidade (psicologo_id, inicio, fim)
  VALUES (1, '2026-11-11 18:00:00', '2026-11-11 14:00:00');

-- TESTE N13 | ESPERADO: erro 3819 | Agendamento com fim antes do início
INSERT INTO agendamento (psicologo_id, cliente_id, vinculo_id, disponibilidade_id,
                         data_hora_inicio, data_hora_fim)
  VALUES (1, 10, 100, 500, '2026-11-10 17:00:00', '2026-11-10 16:00:00');

-- TESTE N14 | ESPERADO: erro 1451 | Apagar usuário referenciado (nada de negócio é apagado)
DELETE FROM usuario WHERE id = 1;

-- TESTE N15 | ESPERADO: erro 1062 | Documento de Cliente/paciente duplicado (RN-026)
INSERT INTO cliente_paciente (nome, documento, data_nascimento)
  VALUES ('Outro Nome', '000.000.000-00', '2000-01-01');

-- TESTE N16 | ESPERADO: erro 1062 | Mesmo Campo preenchido duas vezes no mesmo Registro
INSERT INTO valor_campo (registro_id, campo_id, valor) VALUES (3000, 71, 'duplicado');

-- TESTE N17 | ESPERADO: erro 3819 | Tipo de Campo inválido
INSERT INTO campo_modelo (modelo_id, nome, tipo, ordem) VALUES (7, 'Campo inválido', 'IMAGEM', 5);

-- TESTE N18 | ESPERADO: erro 1062 | Dois Clientes com o mesmo usuário de acesso
UPDATE cliente_paciente SET usuario_id = 3 WHERE id = 10;
UPDATE cliente_paciente SET usuario_id = 3 WHERE id = 11;

-- TESTE N19 | ESPERADO: erro 3819 | Situação de Usuário fora da RN-002 (não existe INATIVO)
UPDATE usuario SET status = 'INATIVO' WHERE id = 3;

-- TESTE N20 | ESPERADO: erro 3819 | Vínculo ENCERRADO sem motivo (RF-025)
INSERT INTO vinculo (psicologo_id, cliente_id, data_inicio, data_fim, situacao)
  VALUES (3, 11, '2025-01-01', '2025-06-30', 'ENCERRADO');
