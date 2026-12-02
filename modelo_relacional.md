# Modelo relacional (MySQL 8.0.16 ou superior)

Derivado do diagrama de classes de domínio e do DER lógico, e alinhado às RN, RF e ao glossário do projeto.

Convenções: PK = chave primária, FK = chave estrangeira, UK = UNIQUE, NN = NOT NULL.
Todo `id` é `INT AUTO_INCREMENT`. Enumerações são `VARCHAR` com `CHECK`.
`CHECK` só é aplicado a partir do MySQL 8.0.16. As colunas geradas (`GENERATED ALWAYS AS ... STORED`) existem só para criar índices UNIQUE condicionais e não são dados de negócio.

---

## Política de exclusão e inativação

- Dados de negócio e clínicos **nunca são excluídos**. Usa-se inativação (`status`, `ativo`, `situacao`).
- Todas as FKs usam `ON DELETE RESTRICT`, exceto `token_usuario` (`CASCADE`), que é dado de apoio sem valor histórico. A `disponibilidade` também é preservada: a remoção é lógica (`ativa`), porque Agendamentos cancelados ou realizados continuam apontando para ela.
- Auditoria (RN-010): nenhum evento é editado ou excluído. No banco, o usuário de conexão da aplicação recebe só `INSERT` e `SELECT` em `registro_auditoria`.

---

## 1. Identidade e acesso

### usuario
| Coluna | Tipo | Restrições |
|---|---|---|
| id | INT | PK |
| nome | VARCHAR(150) | NN |
| email | VARCHAR(150) | NN, UK |
| identificador | VARCHAR(60) | NN, UK |
| senha_hash | VARCHAR(255) | NULL só enquanto `status = PENDENTE_ATIVACAO` |
| status | VARCHAR(20) | NN, DEFAULT 'PENDENTE_ATIVACAO', CHECK IN (PENDENTE_ATIVACAO, ATIVO, BLOQUEADO) |
| tentativas_falhas | INT | NN, DEFAULT 0, CHECK >= 0 |
| criado_em | DATETIME | NN |

Regra: `CHECK (status = 'PENDENTE_ATIVACAO' OR senha_hash IS NOT NULL)`.

Herança: só o Psicólogo herda de Usuário, e tem atributos próprios, por isso fica em tabela separada (`psicologo`). Administrador, Atendente e Cliente/paciente são **Perfis** (RN-008), ligados ao usuário por `usuario_perfil`. Não existe coluna discriminadora.

### perfil
| Coluna | Tipo | Restrições |
|---|---|---|
| id | INT | PK |
| nome | VARCHAR(50) | NN, UK |
| ativo | BOOLEAN | NN, DEFAULT TRUE |

`ativo` é a Situação do Perfil (Ativo ou Inativo), conforme a RN-008. Não confundir com a Situação do Usuário.

### permissao
| Coluna | Tipo | Restrições |
|---|---|---|
| id | INT | PK |
| operacao | VARCHAR(100) | NN, UK |
| descricao | VARCHAR(255) | |

### usuario_perfil (N:N)
| Coluna | Tipo | Restrições |
|---|---|---|
| usuario_id | INT | PK, FK → usuario(id) |
| perfil_id | INT | PK, FK → perfil(id) |

### perfil_permissao (N:N)
| Coluna | Tipo | Restrições |
|---|---|---|
| perfil_id | INT | PK, FK → perfil(id) |
| permissao_id | INT | PK, FK → permissao(id) |

### sessao
| Coluna | Tipo | Restrições |
|---|---|---|
| id | INT | PK |
| usuario_id | INT | NN, FK → usuario(id) |
| inicio | DATETIME | NN |
| fim | DATETIME | |
| motivo_encerramento | VARCHAR(20) | CHECK IN (LOGOUT, INATIVIDADE) |

Regra: `CHECK (fim IS NULL OR fim >= inicio)`.

### token_usuario
| Coluna | Tipo | Restrições |
|---|---|---|
| id | INT | PK |
| usuario_id | INT | NN, FK → usuario(id) ON DELETE CASCADE |
| tipo | VARCHAR(20) | NN, CHECK IN (ATIVACAO, REDEFINICAO_SENHA) |
| hash | VARCHAR(255) | NN, UK |
| expira_em | DATETIME | NN |
| usado_em | DATETIME | |

### registro_auditoria
| Coluna | Tipo | Restrições |
|---|---|---|
| id | INT | PK |
| usuario_id | INT | FK → usuario(id), NULL em tentativa de login com identificador inexistente |
| identificador_informado | VARCHAR(60) | NULL, preenchido quando `usuario_id` é NULL |
| data_hora | DATETIME | NN |
| acao | VARCHAR(100) | NN |
| entidade | VARCHAR(100) | NN (tipo do objeto afetado) |
| entidade_id | INT | NULL (id do objeto afetado, quando houver) |
| resultado | VARCHAR(20) | NN, CHECK IN (SUCESSO, FALHA) |

Regra: `CHECK (usuario_id IS NOT NULL OR identificador_informado IS NOT NULL)`, para que todo evento sempre registre "quem" (RN-011).

---

## 2. Pessoas

### psicologo (subclasse de usuario)
| Coluna | Tipo | Restrições |
|---|---|---|
| usuario_id | INT | PK, FK → usuario(id) |
| registro_profissional | VARCHAR(30) | NN, UK |
| descricao | VARCHAR(500) | |
| contato | VARCHAR(150) | |
| ativo | BOOLEAN | NN, DEFAULT TRUE |

`descricao` e `contato` são os dados que o próprio Psicólogo edita (RN-014). O nome fica em `usuario.nome` e só o Administrador altera. `ativo` é a Situação do Psicólogo: só passa a FALSE depois de encerrar ou transferir todos os seus Vínculos ativos (RN-020, RF-019), e um Psicólogo ativo tem ao menos uma Área (RN-015).

### cliente_paciente
| Coluna | Tipo | Restrições |
|---|---|---|
| id | INT | PK |
| nome | VARCHAR(150) | NN |
| documento | VARCHAR(20) | NN, UK (documento de identificação fictício, RN-026) |
| data_nascimento | DATE | NN |
| contato | VARCHAR(150) | |
| responsavel_nome | VARCHAR(150) | NULL (obrigatório se menor de 18 anos, RN-023) |
| responsavel_contato | VARCHAR(150) | NULL |
| situacao | VARCHAR(10) | NN, DEFAULT 'ATIVO', CHECK IN (ATIVO, INATIVO) |
| usuario_id | INT | UK, FK → usuario(id) (acesso de consulta, opcional) |

O Responsável legal é dado do cadastro, e não entidade própria (PR-06).

### area_atuacao
| Coluna | Tipo | Restrições |
|---|---|---|
| id | INT | PK |
| nome | VARCHAR(80) | NN, UK |
| ativa | BOOLEAN | NN, DEFAULT TRUE |

### psicologo_area (N:N)
| Coluna | Tipo | Restrições |
|---|---|---|
| psicologo_id | INT | PK, FK → psicologo(usuario_id) |
| area_id | INT | PK, FK → area_atuacao(id) |

### vinculo
| Coluna | Tipo | Restrições |
|---|---|---|
| id | INT | PK |
| psicologo_id | INT | NN, FK → psicologo(usuario_id) |
| cliente_id | INT | NN, FK → cliente_paciente(id) |
| data_inicio | DATE | NN |
| data_fim | DATE | |
| motivo_encerramento | VARCHAR(255) | |
| situacao | VARCHAR(10) | NN, DEFAULT 'ATIVO', CHECK IN (ATIVO, ENCERRADO) |
| ativo_flag | TINYINT | Coluna gerada: `IF(situacao = 'ATIVO', 1, NULL)` STORED |

Regras:
- `UNIQUE (psicologo_id, cliente_id, ativo_flag)`: como o MySQL aceita vários NULL em UNIQUE, o par pode ter vários vínculos encerrados e **no máximo um ativo** (RN-017).
- `CHECK (data_fim IS NULL OR data_fim >= data_inicio)`.
- `CHECK ((situacao = 'ATIVO' AND data_fim IS NULL) OR (situacao = 'ENCERRADO' AND data_fim IS NOT NULL))`.
- `CHECK ((situacao = 'ATIVO' AND motivo_encerramento IS NULL) OR (situacao = 'ENCERRADO' AND motivo_encerramento IS NOT NULL))`: o encerramento registra o motivo (RF-025). Na transferência, a aplicação preenche "Transferência".
- `UNIQUE (id, psicologo_id, cliente_id)`: necessário para a FK composta de `agendamento`.

---

## 3. Agenda

### disponibilidade
| Coluna | Tipo | Restrições |
|---|---|---|
| id | INT | PK |
| psicologo_id | INT | NN, FK → psicologo(usuario_id) |
| inicio | DATETIME | NN |
| fim | DATETIME | NN |
| ativa | BOOLEAN | NN, DEFAULT TRUE (FALSE = removida logicamente) |

Regras:
- `CHECK (fim > inicio)`. É um intervalo de data e hora (RF-035); recorrência semanal não faz parte do escopo.
- `UNIQUE (id, psicologo_id)`: necessário para a FK composta de `agendamento`.
- Remover uma Disponibilidade é marcar `ativa = FALSE`, e só é permitido sem Agendamento ativo (RF-036, RN-034). O histórico de Agendamentos cancelados ou realizados continua apontando para ela.

### agendamento
| Coluna | Tipo | Restrições |
|---|---|---|
| id | INT | PK |
| psicologo_id | INT | NN, FK → psicologo(usuario_id) |
| cliente_id | INT | NN, FK → cliente_paciente(id) |
| vinculo_id | INT | NN, FK → vinculo(id) |
| disponibilidade_id | INT | NN, FK → disponibilidade(id) |
| data_hora_inicio | DATETIME | NN |
| data_hora_fim | DATETIME | NN (início e fim informados na criação, sem duração fixa) |
| situacao | VARCHAR(12) | NN, DEFAULT 'AGENDADO', CHECK IN (AGENDADO, CONFIRMADO, CANCELADO, REALIZADO, FALTOU) |
| motivo_cancelamento | VARCHAR(255) | |
| cancelado_por_id | INT | FK → usuario(id), NULL |
| cancelado_em | DATETIME | NULL |
| psicologo_id_ativo | INT | Coluna gerada: `IF(situacao <> 'CANCELADO', psicologo_id, NULL)` STORED |
| cliente_id_ativo | INT | Coluna gerada: `IF(situacao <> 'CANCELADO', cliente_id, NULL)` STORED |

Regras:
- `CHECK (data_hora_fim > data_hora_inicio)`.
- `FOREIGN KEY (disponibilidade_id, psicologo_id) REFERENCES disponibilidade (id, psicologo_id)`: a Disponibilidade do Agendamento é do mesmo psicólogo (RN-029).
- `FOREIGN KEY (vinculo_id, psicologo_id, cliente_id) REFERENCES vinculo (id, psicologo_id, cliente_id)`: o Vínculo do Agendamento é do mesmo par psicólogo/cliente (RN-031). Para essa FK existir, `vinculo` precisa de `UNIQUE (id, psicologo_id, cliente_id)`. A FK não verifica a situação do Vínculo: que ele esteja `ATIVO` ao criar o Agendamento é validado na aplicação. Agendamentos `REALIZADO` ou `FALTOU` continuam apontando para um Vínculo depois de encerrado.
- `UNIQUE (id, psicologo_id, cliente_id)`: necessário para a FK composta de `atendimento`.
- `CHECK (situacao <> 'CANCELADO' OR (motivo_cancelamento IS NOT NULL AND cancelado_por_id IS NOT NULL AND cancelado_em IS NOT NULL))` (RN-032).
- `UNIQUE (psicologo_id_ativo, data_hora_inicio)` e `UNIQUE (cliente_id_ativo, data_hora_inicio)`: duas solicitações para o mesmo início resultam em um só Agendamento não cancelado (RNF-012, RN-030), e um horário cancelado pode ser reagendado.
- Esses índices só impedem **o mesmo horário de início**. Sobreposição de intervalos (ex.: 14h às 15h e 14h30 às 15h30) precisa ser validada na aplicação, de forma atômica (transação com bloqueio da agenda do psicólogo).

---

## 4. Atendimento e inovação (DEC-01)

### tipo_atendimento
| Coluna | Tipo | Restrições |
|---|---|---|
| id | INT | PK |
| area_id | INT | NN, FK → area_atuacao(id) |
| nome | VARCHAR(80) | NN |
| ativo | BOOLEAN | NN, DEFAULT TRUE |

Regra: `UNIQUE (area_id, nome)`. Exemplos de `nome`: primeiro atendimento, retorno.

### modelo_registro
| Coluna | Tipo | Restrições |
|---|---|---|
| id | INT | PK |
| area_id | INT | NN, FK → area_atuacao(id) |
| nome | VARCHAR(100) | NN |
| versao | INT | NN, DEFAULT 1 |
| ativo | BOOLEAN | NN, DEFAULT TRUE |

Regra: `UNIQUE (area_id, nome, versao)`. Alterar um modelo cria uma nova linha com `versao + 1`, e os registros antigos continuam apontando para a versão com que foram criados.

### campo_modelo
| Coluna | Tipo | Restrições |
|---|---|---|
| id | INT | PK |
| modelo_id | INT | NN, FK → modelo_registro(id) |
| nome | VARCHAR(100) | NN |
| tipo | VARCHAR(12) | NN, CHECK IN (TEXTO_CURTO, TEXTO_LONGO, NUMERO, DATA, BOOLEANO, LISTA) |
| obrigatorio | BOOLEAN | NN, DEFAULT FALSE |
| classificacao | VARCHAR(15) | NN, CHECK IN (ADMINISTRATIVO, RESTRITO) |
| ordem | INT | NN |

Regras:
- `UNIQUE (modelo_id, nome)`.
- Os tipos permitidos são os registrados na Plataforma (RN-045). Incluir um novo tipo exige uma nova classe de validação e o registro do tipo, que inclui acrescentar o valor ao `CHECK` da coluna `tipo` (RNF-018).

### opcao_campo
| Coluna | Tipo | Restrições |
|---|---|---|
| id | INT | PK |
| campo_id | INT | NN, FK → campo_modelo(id) |
| valor | VARCHAR(100) | NN |
| ordem | INT | NN |

Regra: `UNIQUE (campo_id, valor)`. Usada só quando `campo_modelo.tipo = 'LISTA'`.

### atendimento
| Coluna | Tipo | Restrições |
|---|---|---|
| id | INT | PK |
| agendamento_id | INT | UK, NULL (Agendamento de origem, quando houver) |
| psicologo_id | INT | NN, FK → psicologo(usuario_id) |
| cliente_id | INT | NN, FK → cliente_paciente(id) |
| tipo_atendimento_id | INT | NN, FK → tipo_atendimento(id) |
| data_hora | DATETIME | NN |

Regras:
- `FOREIGN KEY (agendamento_id, psicologo_id, cliente_id) REFERENCES agendamento (id, psicologo_id, cliente_id)`: quando há Agendamento de origem, o psicólogo e o cliente do Atendimento são obrigatoriamente os do Agendamento. Quando `agendamento_id` é NULL, o MySQL (InnoDB) não verifica essa FK.
- Para essa FK existir, `agendamento` precisa de `UNIQUE (id, psicologo_id, cliente_id)`.
- Como o MySQL aceita vários NULL em UNIQUE, cada Agendamento origina no máximo um Atendimento, e podem existir vários Atendimentos sem Agendamento.

### registro_atendimento
| Coluna | Tipo | Restrições |
|---|---|---|
| id | INT | PK |
| atendimento_id | INT | NN, FK → atendimento(id) |
| modelo_id | INT | NN, FK → modelo_registro(id) |
| data_hora | DATETIME | NN |

### valor_campo
| Coluna | Tipo | Restrições |
|---|---|---|
| registro_id | INT | PK, FK → registro_atendimento(id) |
| campo_id | INT | PK, FK → campo_modelo(id) |
| valor | TEXT | |
| disponibilizado | BOOLEAN | NN, DEFAULT FALSE |

`disponibilizado` marca o valor que o Psicólogo do Atendimento decidiu mostrar ao Cliente/paciente (RN-041, RF-051). O Cliente/paciente consulta só os valores com `disponibilizado = TRUE` (RF-052).

---

## Normalização

**1FN:** todas as colunas guardam um único valor atômico. As opções de um campo do tipo lista ficam em `opcao_campo` (uma linha por opção) e não em uma coluna com várias opções. Os dois contatos (`contato`, `responsavel_contato`) são textos simples, sem lista.

**2FN:** nas tabelas com PK simples não há dependência parcial. Nas tabelas com PK composta, `usuario_perfil`, `perfil_permissao` e `psicologo_area` não têm coluna além da chave, e `valor_campo.valor` depende do par (registro, campo) inteiro, pois é o valor de **um campo em um registro**.

**3FN:** nenhum atributo comum depende de outro atributo comum. Exemplos de decisões tomadas para isso:
- A área de um atendimento vem de `tipo_atendimento.area_id`: `atendimento` não tem `area_id`, o que evita inconsistência entre a área e o Tipo.
- A permissão efetiva do usuário não é gravada: é calculada pela união dos perfis (RN-006).
- Usuário, Psicólogo e Cliente/paciente guardam cada dado em um só lugar (nome e e-mail em `usuario`, registro profissional em `psicologo`).

**Redundâncias assumidas (e por quê):**
- `vinculo.situacao` pode ser deduzida de `data_fim` (NULL = ativo). Foi mantida porque faz parte do modelo de classes (`situacao` e `estaAtivo()`) e do glossário. O `CHECK` entre as duas colunas impede que fiquem inconsistentes.
- `responsavel_nome` e `responsavel_contato` ficam no cadastro do cliente, e se um responsável tiver dois menores os dados se repetem. Isso é consequência da decisão PR-06 (Responsável legal é dado do cadastro, e não Ator ou entidade própria).
- `atendimento.psicologo_id` e `atendimento.cliente_id` repetem os dados do `agendamento` quando há Agendamento de origem. Foram mantidos porque o Atendimento pode existir sem Agendamento, e a FK composta garante que os valores coincidam.
- `agendamento.psicologo_id` repete o psicólogo da Disponibilidade. Foi mantido para os índices UNIQUE de mesmo início (RNF-012) e a FK composta garante que coincidam.
- `agendamento.psicologo_id` e `agendamento.cliente_id` também repetem o par do Vínculo (`agendamento.vinculo_id`). Foram mantidos pelos mesmos índices UNIQUE e pela FK composta para `vinculo (id, psicologo_id, cliente_id)`, que impede divergência. Em troca, o Agendamento fica rastreável até o Vínculo e o cancelamento automático é uma consulta simples por `vinculo_id`.
- As colunas geradas (`ativo_flag`, `psicologo_id_ativo`, `cliente_id_ativo`) são derivadas e existem só para índices; não são dados de negócio.

---

## Regras que o banco não garante (ficam na aplicação)

- Usuário com pelo menos 1 perfil; psicólogo com pelo menos 1 área (RN-015); modelo com pelo menos 1 campo.
- Campo do tipo `LISTA` com pelo menos 1 opção, e valor preenchido igual a uma das opções.
- Campo `obrigatorio` preenchido no registro, e `valor` compatível com o `tipo` do campo.
- O campo preenchido em `valor_campo` pertence ao mesmo modelo do `registro_atendimento` (`campo_modelo.modelo_id = registro_atendimento.modelo_id`).
- Registro de atendimento usa um modelo da área do tipo de atendimento, e essa área deve ser uma das áreas do psicólogo.
- Atendimento exige Vínculo ativo entre o Psicólogo e o Cliente/paciente, com ou sem Agendamento. Se houver Agendamento de origem, ele passa para `REALIZADO` ao registrar o Atendimento (RF-042, RN-028).
- Início e fim do Agendamento dentro da Disponibilidade a que ele pertence (RF-038, RN-029). A FK composta garante só que a Disponibilidade é do mesmo psicólogo.
- Ao encerrar ou transferir um Vínculo, os Agendamentos futuros dele em `AGENDADO` ou `CONFIRMADO` são cancelados automaticamente na mesma operação (RN-050), com `cancelado_por_id` = quem encerrou ou transferiu o Vínculo, `cancelado_em` = momento da operação e `motivo_cancelamento` = "Vínculo encerrado" ou "Vínculo transferido", o que satisfaz o `CHECK` da RN-032. O cliente é notificado (RF-043); `REALIZADO` e `FALTOU` são preservados, e os cancelados não são repassados ao novo Psicólogo. A busca é por `agendamento.vinculo_id`.
- Todo Atendimento tem um Tipo de atendimento ativo da Área em que é registrado; toda Área ativa tem ao menos um Tipo ativo; Tipo inativo não é usado em novos Atendimentos.
- Cliente/paciente menor de 18 anos exige `responsavel_nome` (RN-023): depende da data atual, que o MySQL não aceita dentro de um `CHECK`.
- Sobreposição de Agendamentos não cancelados do mesmo psicólogo ou do mesmo cliente (RN-030): há sobreposição quando o início de cada um é anterior ao fim do outro, e intervalos que apenas se tocam não se sobrepõem.
- Agendamento só com Vínculo `ATIVO` e Cliente/paciente `ATIVO` (RN-031) no momento da criação. O banco garante que o `vinculo_id` é do par psicólogo/cliente do Agendamento (FK composta), mas não a situação do Vínculo nem a do cliente.
- Cada Área tem no máximo um Modelo vigente (RN-047).
- Inativar Psicólogo só sem Vínculo ativo (RN-020).
- Só o Psicólogo do Atendimento altera `valor_campo.disponibilizado`, e cada alteração é auditada (RN-039, RN-041, RN-042).
- Acesso a campos `RESTRITO` por `PoliticaDeAcesso` (perfil, vínculo e classificação), e o Administrador não lê esses valores.
