# Dicionário de dados

Descreve cada dado persistido pela Plataforma, com tipo, obrigatoriedade, valores permitidos, regras e origem. Segue o modelo relacional (MySQL 8.0.16 ou superior) e usa os mesmos nomes de tabelas e colunas. Todos os exemplos e testes usam dados fictícios (RE-03, RN-043).

## Como ler

**Colunas de cada tabela**

| Coluna | Significado |
|---|---|
| Atributo | Nome da coluna no banco. |
| Tipo | Tipo de dado. `INT` com `AUTO_INCREMENT` nas chaves `id`. |
| Obrig. | **Sim**: não pode ser nulo. **Não**: pode ser nulo. **Cond.**: obrigatório só em certa condição, descrita em Regras. |
| Domínio | Valores ou formato permitidos. |
| Regras | Restrições e regras de negócio que se aplicam ao dado (RF, RN e RNF do dossiê). |
| Origem | Quem ou o que fornece o dado. |

**Valores de Origem**

| Origem | Significado |
|---|---|
| Administrador, Psicólogo, Atendente | Dado informado por esse Ator na operação indicada. |
| Usuário | Dado informado pela própria pessoa em operação sobre a própria conta. |
| Sistema | Gerado ou atualizado automaticamente pela Plataforma. |
| Derivado | Calculado a partir de outras colunas, existe só para criar índices e não é dado de negócio. |
| Configuração | Cadastro de apoio definido na configuração da Plataforma. |

Siglas das chaves: PK = chave primária, FK = chave estrangeira, UK = valor único.

---

## Enumerações

| Enumeração | Usada em | Valores permitidos |
|---|---|---|
| StatusUsuario | `usuario.status` | `PENDENTE_ATIVACAO`, `ATIVO`, `BLOQUEADO` |
| TipoToken | `token_usuario.tipo` | `ATIVACAO`, `REDEFINICAO_SENHA` |
| MotivoEncerramento | `sessao.motivo_encerramento` | `LOGOUT`, `INATIVIDADE` |
| ResultadoAuditoria | `registro_auditoria.resultado` | `SUCESSO`, `FALHA` |
| SituacaoCliente | `cliente_paciente.situacao` | `ATIVO`, `INATIVO` |
| SituacaoVinculo | `vinculo.situacao` | `ATIVO`, `ENCERRADO` |
| StatusAgendamento | `agendamento.situacao` | `AGENDADO`, `CONFIRMADO`, `CANCELADO`, `REALIZADO`, `FALTOU` |
| TipoCampo | `campo_modelo.tipo` | `TEXTO_CURTO`, `TEXTO_LONGO`, `NUMERO`, `DATA`, `BOOLEANO`, `LISTA` |
| Classificacao | `campo_modelo.classificacao` | `ADMINISTRATIVO`, `RESTRITO` |

**Transições permitidas**

- Usuário (RN-002): `PENDENTE_ATIVACAO` → `ATIVO` pela Ativação; `ATIVO` ⇄ `BLOQUEADO` por bloqueio e desbloqueio; `BLOQUEADO` não volta a `PENDENTE_ATIVACAO`.
- Agendamento (RN-028): `AGENDADO` → `CONFIRMADO`, `CANCELADO`, `REALIZADO` ou `FALTOU`; `CONFIRMADO` → `CANCELADO`, `REALIZADO` ou `FALTOU`. `CANCELADO`, `REALIZADO` e `FALTOU` são finais.
- Vínculo (RN-017): `ATIVO` → `ENCERRADO`, sem retorno.

---

## 1. Identidade e acesso

### usuario

Pessoa com conta de acesso. Só o Psicólogo tem tabela própria (`psicologo`); Administrador, Atendente e Cliente/paciente são Perfis.

| Atributo | Tipo | Obrig. | Domínio | Regras | Origem |
|---|---|---|---|---|---|
| id (PK) | INT | Sim | Inteiro positivo | Gerado automaticamente. | Sistema |
| nome | VARCHAR(150) | Sim | Texto até 150 caracteres | Só o Administrador altera o nome de um Psicólogo (RN-014). | Administrador (RF-003) |
| email | VARCHAR(150) | Sim | E-mail válido, único | Destino do e-mail de Ativação e de redefinição de Senha (RF-004, RF-005). | Administrador (RF-003) |
| identificador | VARCHAR(60) | Sim | Texto até 60 caracteres, único | Usado no Login (RF-001). | Administrador (RF-003) |
| senha_hash | VARCHAR(255) | Cond. | Hash irreversível com salt | Nulo só enquanto `status` = `PENDENTE_ATIVACAO`. Nunca exibida, registrada ou enviada em texto puro, nem ao Administrador (RNF-001, RN-007, RE-04). Mínimo de 8 caracteres, com letras e números, validado antes de gerar o hash (RN-004). | Usuário (RF-004, RF-005, RF-006); hash gerado pelo Sistema |
| status | VARCHAR(20) | Sim | StatusUsuario; padrão `PENDENTE_ATIVACAO` | Transições conforme RN-002. O Administrador não bloqueia a própria conta (RN-009). Não existe a situação "Inativo" para Usuário (RN-002). | Sistema; Administrador no bloqueio e desbloqueio (RF-007) |
| tentativas_falhas | INT | Sim | Inteiro maior ou igual a 0; padrão 0 | Aumenta a cada Login com Senha incorreta. Ao chegar a 5 tentativas consecutivas, a conta é bloqueada e só o Administrador desbloqueia (RN-005, RF-008). | Sistema |
| criado_em | DATETIME | Sim | Data e hora | Preenchido na criação do Usuário. | Sistema |

### perfil

Conjunto nomeado de Permissões. Perfis padrão: Administrador, Psicólogo, Atendente e Cliente/paciente.

| Atributo | Tipo | Obrig. | Domínio | Regras | Origem |
|---|---|---|---|---|---|
| id (PK) | INT | Sim | Inteiro positivo | Gerado automaticamente. | Sistema |
| nome | VARCHAR(50) | Sim | Texto até 50 caracteres, único | Perfis não são excluídos, apenas inativados, inclusive os quatro padrão (RN-008). | Administrador (RF-009) |
| ativo | BOOLEAN | Sim | Verdadeiro ou falso; padrão verdadeiro | Um Perfil só é inativado quando não há Usuário ativo nele, e Perfil inativo não é atribuído a Usuários (RN-008). | Administrador (RF-009) |

### permissao

Autorização para realizar uma operação sobre um tipo de informação.

| Atributo | Tipo | Obrig. | Domínio | Regras | Origem |
|---|---|---|---|---|---|
| id (PK) | INT | Sim | Inteiro positivo | Gerado automaticamente. | Sistema |
| operacao | VARCHAR(100) | Sim | Texto até 100 caracteres, único | Identifica a operação autorizada (consultar, criar, alterar, desativar) sobre um tipo de informação. | Configuração |
| descricao | VARCHAR(255) | Não | Texto até 255 caracteres | — | Configuração |

### usuario_perfil

Associa Usuários a Perfis (N:N). Um Usuário tem um ou mais Perfis (PR-05).

| Atributo | Tipo | Obrig. | Domínio | Regras | Origem |
|---|---|---|---|---|---|
| usuario_id (PK, FK) | INT | Sim | `usuario.id` | As Permissões efetivas do Usuário são a união das Permissões de seus Perfis (RN-006). | Administrador (RF-010) |
| perfil_id (PK, FK) | INT | Sim | `perfil.id` | — | Administrador (RF-010) |

### perfil_permissao

Associa Perfis a Permissões (N:N).

| Atributo | Tipo | Obrig. | Domínio | Regras | Origem |
|---|---|---|---|---|---|
| perfil_id (PK, FK) | INT | Sim | `perfil.id` | — | Administrador (RF-011) |
| permissao_id (PK, FK) | INT | Sim | `permissao.id` | — | Administrador (RF-011) |

### sessao

Período autenticado de um Usuário.

| Atributo | Tipo | Obrig. | Domínio | Regras | Origem |
|---|---|---|---|---|---|
| id (PK) | INT | Sim | Inteiro positivo | Gerado automaticamente. | Sistema |
| usuario_id (FK) | INT | Sim | `usuario.id` | — | Sistema |
| inicio | DATETIME | Sim | Data e hora | Preenchido no Login (RF-001). | Sistema |
| fim | DATETIME | Não | Data e hora maior ou igual a `inicio` | Preenchido ao encerrar a Sessão (RF-002). A Sessão expira após 30 minutos de inatividade (RNF-003). | Sistema |
| motivo_encerramento | VARCHAR(20) | Não | MotivoEncerramento | Preenchido junto com `fim`. | Sistema |

### token_usuario

Token de uso único para Ativação e redefinição de Senha.

| Atributo | Tipo | Obrig. | Domínio | Regras | Origem |
|---|---|---|---|---|---|
| id (PK) | INT | Sim | Inteiro positivo | Gerado automaticamente. | Sistema |
| usuario_id (FK) | INT | Sim | `usuario.id` | Excluído junto com o Usuário (`ON DELETE CASCADE`), por ser dado de apoio sem valor histórico. | Sistema |
| tipo | VARCHAR(20) | Sim | TipoToken | — | Sistema |
| hash | VARCHAR(255) | Sim | Texto até 255 caracteres, único | Guarda o hash do token, e não o token em texto puro. | Sistema |
| expira_em | DATETIME | Sim | Data e hora | O link de Ativação vale 48 horas (RN-003). | Sistema |
| usado_em | DATETIME | Não | Data e hora | Preenchido ao usar o token, que é de uso único (RN-003). | Sistema |

### registro_auditoria

Trilha não editável de eventos (Auditoria).

| Atributo | Tipo | Obrig. | Domínio | Regras | Origem |
|---|---|---|---|---|---|
| id (PK) | INT | Sim | Inteiro positivo | Gerado automaticamente. | Sistema |
| usuario_id (FK) | INT | Cond. | `usuario.id` | Nulo apenas em tentativa de Login com identificador inexistente. Nos eventos de envio de Notificação por e-mail, é o Usuário que criou ou cancelou o Agendamento. | Sistema |
| identificador_informado | VARCHAR(60) | Cond. | Texto até 60 caracteres | Preenchido quando `usuario_id` é nulo. Todo evento registra "quem" (RN-011). | Sistema |
| data_hora | DATETIME | Sim | Data e hora | — | Sistema |
| acao | VARCHAR(100) | Sim | Texto até 100 caracteres | Registra os eventos obrigatórios da RN-053 (Login com sucesso e com falha, bloqueio e desbloqueio de Usuário, criação e alteração de cadastros e acesso a Informação restrita, inclusive o negado, RF-053) e cada tentativa de envio de Notificação por e-mail (RNF-013). | Sistema |
| entidade | VARCHAR(100) | Sim | Texto até 100 caracteres | Tipo do objeto afetado. No envio de Notificação, é o Agendamento. | Sistema |
| entidade_id | INT | Não | Inteiro positivo | Id do objeto afetado, quando houver. No envio de Notificação, é o id do Agendamento. | Sistema |
| resultado | VARCHAR(20) | Sim | ResultadoAuditoria | Se o acesso a Informação restrita não puder ser registrado, o acesso é negado (RNF-016). No envio de Notificação, indica o sucesso ou a falha de cada tentativa (RNF-013). | Sistema |

Regras da tabela: nenhum Perfil edita ou exclui eventos (RN-010); a própria consulta à Auditoria também é registrada (RN-012). Cada tentativa de envio de Notificação por e-mail (RF-043) gera uma linha, incluindo os reenvios (até 3 vezes). A falha no envio não desfaz o Agendamento (RNF-013).

---

## 2. Pessoas

### psicologo

Subclasse de `usuario`, com a mesma chave. Perfil profissional do Psicólogo.

| Atributo | Tipo | Obrig. | Domínio | Regras | Origem |
|---|---|---|---|---|---|
| usuario_id (PK, FK) | INT | Sim | `usuario.id` | O Usuário deve ter o Perfil Psicólogo (RF-018). | Administrador (RF-018) |
| registro_profissional | VARCHAR(30) | Sim | Texto até 30 caracteres, único | Único por Psicólogo (RN-016). Informado manualmente, sem validação externa (FE-07). Só o Administrador altera (RN-014). | Administrador (RF-018) |
| descricao | VARCHAR(500) | Não | Texto até 500 caracteres | O Psicólogo edita a própria descrição (RN-014, RF-020). | Psicólogo |
| contato | VARCHAR(150) | Não | Texto até 150 caracteres | O Psicólogo edita o próprio contato (RN-014, RF-020). | Administrador (RF-018); Psicólogo (RF-020) |
| ativo | BOOLEAN | Sim | Verdadeiro ou falso; padrão verdadeiro | Psicólogo com Vínculos ativos só é inativado depois de encerrá-los ou transferi-los (RN-020). Psicólogo ativo tem ao menos uma Área de Atuação (RN-015). | Administrador (RF-019) |

### cliente_paciente

Pessoa física atendida em qualquer Área de Atuação. O cadastro contém só Informação administrativa (RN-024).

| Atributo | Tipo | Obrig. | Domínio | Regras | Origem |
|---|---|---|---|---|---|
| id (PK) | INT | Sim | Inteiro positivo | Gerado automaticamente. | Sistema |
| nome | VARCHAR(150) | Sim | Texto até 150 caracteres | Dado fictício (RE-03). | Administrador ou Atendente (RF-027) |
| documento | VARCHAR(20) | Sim | Texto até 20 caracteres, único | Documento de identificação fictício, único por Cliente/paciente (RN-026). | Administrador ou Atendente (RF-027) |
| data_nascimento | DATE | Sim | Data | Define se o Cliente/paciente é menor de 18 anos. | Administrador ou Atendente (RF-027) |
| contato | VARCHAR(150) | Não | Texto até 150 caracteres | — | Administrador ou Atendente (RF-027) |
| responsavel_nome | VARCHAR(150) | Cond. | Texto até 150 caracteres | Obrigatório se o Cliente/paciente tem menos de 18 anos (RN-023, PR-06). Validado na aplicação, porque depende da data atual. | Administrador ou Atendente (RF-030) |
| responsavel_contato | VARCHAR(150) | Não | Texto até 150 caracteres | O Responsável legal é dado do cadastro, e não Ator nem Usuário (PR-06). | Administrador ou Atendente (RF-030) |
| situacao | VARCHAR(10) | Sim | SituacaoCliente; padrão `ATIVO` | Cliente/paciente inativo não recebe novos Agendamentos (RN-022). Não é excluído, só inativado (RN-026). | Administrador ou Atendente (RF-029) |
| usuario_id (FK) | INT | Não | `usuario.id`, único | Acesso de consulta opcional, com Perfil Cliente/paciente (RF-033). | Administrador (RF-033) |

### area_atuacao

Campo de prática da Psicologia, configurável pelo Administrador.

| Atributo | Tipo | Obrig. | Domínio | Regras | Origem |
|---|---|---|---|---|---|
| id (PK) | INT | Sim | Inteiro positivo | Gerado automaticamente. | Sistema |
| nome | VARCHAR(80) | Sim | Texto até 80 caracteres, único | Criar uma Área é possível só por configuração, sem alterar código (RNF-008). | Administrador (RF-022) |
| ativa | BOOLEAN | Sim | Verdadeiro ou falso; padrão verdadeiro | Área inativa não recebe novos Atendimentos, mas os existentes são preservados (RN-021). | Administrador (RF-022) |

### psicologo_area

Associa Psicólogos a Áreas de Atuação (N:N).

| Atributo | Tipo | Obrig. | Domínio | Regras | Origem |
|---|---|---|---|---|---|
| psicologo_id (PK, FK) | INT | Sim | `psicologo.usuario_id` | Um Psicólogo ativo tem pelo menos uma Área (RN-015). Validado na aplicação. | Administrador (RF-023) |
| area_id (PK, FK) | INT | Sim | `area_atuacao.id` | — | Administrador (RF-023) |

### vinculo

Relação formal entre Psicólogo e Cliente/paciente. É a condição para o Psicólogo acessar Informação restrita daquele Cliente/paciente (RN-018).

| Atributo | Tipo | Obrig. | Domínio | Regras | Origem |
|---|---|---|---|---|---|
| id (PK) | INT | Sim | Inteiro positivo | Gerado automaticamente. | Sistema |
| psicologo_id (FK) | INT | Sim | `psicologo.usuario_id` | — | Administrador (RF-024) |
| cliente_id (FK) | INT | Sim | `cliente_paciente.id` | Não pode haver dois Vínculos ativos entre o mesmo par (RN-017). | Administrador (RF-024) |
| data_inicio | DATE | Sim | Data | — | Administrador (RF-024) |
| data_fim | DATE | Cond. | Data maior ou igual a `data_inicio` | Nula se `situacao` = `ATIVO`; obrigatória se `ENCERRADO`. | Administrador (RF-025) |
| motivo_encerramento | VARCHAR(255) | Cond. | Texto até 255 caracteres | Nulo se `situacao` = `ATIVO`; obrigatório se `ENCERRADO` (RF-025). Na transferência, a aplicação preenche "Transferência". | Administrador (RF-025) |
| situacao | VARCHAR(10) | Sim | SituacaoVinculo; padrão `ATIVO` | Somente o Administrador cria, encerra e transfere Vínculos. A transferência encerra o anterior e cria o novo na mesma operação (RN-019). Psicólogo com Vínculos ativos só é inativado depois de encerrá-los ou transferi-los (RN-020). | Administrador (RF-025) |
| ativo_flag | TINYINT | — | 1 quando ativo, nulo quando encerrado | Coluna gerada, usada no índice que permite no máximo um Vínculo ativo por par. | Derivado |

---

## 3. Agenda

### disponibilidade

Intervalo de data e hora em que o Psicólogo aceita Agendamentos.

| Atributo | Tipo | Obrig. | Domínio | Regras | Origem |
|---|---|---|---|---|---|
| id (PK) | INT | Sim | Inteiro positivo | Gerado automaticamente. | Sistema |
| psicologo_id (FK) | INT | Sim | `psicologo.usuario_id` | O Psicólogo gerencia apenas a própria Agenda (RN-033). | Psicólogo (RF-035) |
| inicio | DATETIME | Sim | Data e hora | — | Psicólogo (RF-035) |
| fim | DATETIME | Sim | Data e hora maior que `inicio` | — | Psicólogo (RF-035) |
| ativa | BOOLEAN | Sim | Verdadeiro ou falso; padrão verdadeiro | Remover é marcar como falso, e só é permitido sem Agendamento não cancelado (RF-036, RN-034). | Psicólogo (RF-036) |

### agendamento

Reserva de um horário da Disponibilidade para um Cliente/paciente.

| Atributo | Tipo | Obrig. | Domínio | Regras | Origem |
|---|---|---|---|---|---|
| id (PK) | INT | Sim | Inteiro positivo | Gerado automaticamente. | Sistema |
| psicologo_id (FK) | INT | Sim | `psicologo.usuario_id` | Deve coincidir com o Psicólogo da Disponibilidade e do Vínculo. | Psicólogo ou Atendente (RF-038) |
| cliente_id (FK) | INT | Sim | `cliente_paciente.id` | Deve coincidir com o Cliente/paciente do Vínculo. Cliente inativo não recebe Agendamentos (RN-022). | Psicólogo ou Atendente (RF-038) |
| vinculo_id (FK) | INT | Sim | `vinculo.id` | O Vínculo deve ser do par Psicólogo/Cliente do Agendamento e estar ativo na criação (RN-031). | Psicólogo ou Atendente (RF-038) |
| disponibilidade_id (FK) | INT | Sim | `disponibilidade.id` | A Disponibilidade é do mesmo Psicólogo, e o Agendamento fica contido integralmente nela (RN-029). Uma Disponibilidade admite vários Agendamentos não cancelados, desde que sem sobreposição (RN-030). | Psicólogo ou Atendente (RF-038) |
| data_hora_inicio | DATETIME | Sim | Data e hora | Dois Agendamentos não cancelados do mesmo Psicólogo ou do mesmo Cliente não podem começar no mesmo horário (RNF-012). Sobreposição de intervalos é validada na aplicação (RN-030). | Psicólogo ou Atendente (RF-038) |
| data_hora_fim | DATETIME | Sim | Data e hora maior que `data_hora_inicio` | Início e fim informados na criação, sem duração fixa. | Psicólogo ou Atendente (RF-038) |
| situacao | VARCHAR(12) | Sim | StatusAgendamento; padrão `AGENDADO` | Transições conforme RN-028. O Atendente pode agendar, confirmar e cancelar (RN-033). Ao registrar um Atendimento a partir do Agendamento, passa a `REALIZADO` (RN-037). | Psicólogo ou Atendente (RF-040, RF-041, RF-042); Sistema (RN-037) |
| motivo_cancelamento | VARCHAR(255) | Cond. | Texto até 255 caracteres | Obrigatório se `situacao` = `CANCELADO` (RN-032). No cancelamento automático por encerramento ou transferência de Vínculo, o Sistema preenche "Vínculo encerrado" ou "Vínculo transferido" (RN-050). | Psicólogo ou Atendente (RF-041); Sistema |
| cancelado_por_id (FK) | INT | Cond. | `usuario.id` | Obrigatório se `CANCELADO`. No cancelamento automático, é quem encerrou ou transferiu o Vínculo. | Sistema (RF-041) |
| cancelado_em | DATETIME | Cond. | Data e hora | Obrigatório se `CANCELADO`. O cancelamento só ocorre antes da realização (RN-032). | Sistema (RF-041) |
| psicologo_id_ativo | INT | — | Igual a `psicologo_id` se não cancelado; senão nulo | Coluna gerada, usada no índice de mesmo início. | Derivado |
| cliente_id_ativo | INT | — | Igual a `cliente_id` se não cancelado; senão nulo | Coluna gerada, usada no índice de mesmo início. | Derivado |

Regra de cancelamento automático: ao encerrar ou transferir um Vínculo, os Agendamentos futuros dele em `AGENDADO` ou `CONFIRMADO` são cancelados automaticamente na mesma operação (RN-050) e o Cliente/paciente é notificado (RF-043). `REALIZADO` e `FALTOU` são preservados, e os cancelados não são repassados ao novo Psicólogo. A Notificação traz apenas data, hora e nome do Psicólogo (RN-035). O resultado de cada tentativa de envio é registrado em `registro_auditoria` (RNF-013).

---

## 4. Atendimento e inovação (DEC-01)

### tipo_atendimento

Classificação do Atendimento, definida no cadastro da Área de Atuação.

| Atributo | Tipo | Obrig. | Domínio | Regras | Origem |
|---|---|---|---|---|---|
| id (PK) | INT | Sim | Inteiro positivo | Gerado automaticamente. | Sistema |
| area_id (FK) | INT | Sim | `area_atuacao.id` | — | Administrador (RF-022) |
| nome | VARCHAR(80) | Sim | Texto até 80 caracteres | Único dentro da Área. Exemplos: primeiro atendimento, retorno. | Administrador (RF-022) |
| ativo | BOOLEAN | Sim | Verdadeiro ou falso; padrão verdadeiro | Tipo inativo não é usado em novos Atendimentos. Toda Área ativa tem ao menos um Tipo ativo. | Administrador (RF-022) |

### modelo_registro

Estrutura de Campos definida pelo Administrador para uma Área de Atuação, com versões.

| Atributo | Tipo | Obrig. | Domínio | Regras | Origem |
|---|---|---|---|---|---|
| id (PK) | INT | Sim | Inteiro positivo | Gerado automaticamente. | Sistema |
| area_id (FK) | INT | Sim | `area_atuacao.id` | Cada Área tem no máximo um Modelo vigente (RN-047). Validado na aplicação. | Administrador (RF-054) |
| nome | VARCHAR(100) | Sim | Texto até 100 caracteres | — | Administrador (RF-054) |
| versao | INT | Sim | Inteiro maior ou igual a 1; padrão 1 | Alterar os Campos cria uma nova linha com `versao` + 1, e os Registros antigos continuam apontando para a versão com que foram criados (RF-056, RN-046). Único por Área e nome. | Sistema (RF-056) |
| ativo | BOOLEAN | Sim | Verdadeiro ou falso; padrão verdadeiro | Inativar um Modelo não altera os Registros já criados (RF-057). | Administrador (RF-057) |

### campo_modelo

Item de um Modelo de registro.

| Atributo | Tipo | Obrig. | Domínio | Regras | Origem |
|---|---|---|---|---|---|
| id (PK) | INT | Sim | Inteiro positivo | Gerado automaticamente. | Sistema |
| modelo_id (FK) | INT | Sim | `modelo_registro.id` | Um Modelo tem pelo menos um Campo. Validado na aplicação. | Administrador (RF-055) |
| nome | VARCHAR(100) | Sim | Texto até 100 caracteres | Único dentro do Modelo. | Administrador (RF-055) |
| tipo | VARCHAR(12) | Sim | TipoCampo | O tipo de um Campo em uso não pode ser alterado; cria-se um novo Campo (RN-048). Os tipos permitidos são os registrados na Plataforma (RN-045). Incluir um novo tipo exige uma nova classe de validação e o registro do tipo, que inclui acrescentar o valor à restrição `CHECK` da coluna (RNF-018). | Administrador (RF-055) |
| obrigatorio | BOOLEAN | Sim | Verdadeiro ou falso; padrão falso | Campo obrigatório sem valor impede salvar o Registro (RN-049). | Administrador (RF-055) |
| classificacao | VARCHAR(15) | Sim | Classificacao | Se não for definida, vale `RESTRITO` (RN-044). Campos `RESTRITO` são Informação restrita, e o Administrador não os lê (DEC-03). | Administrador (RF-055) |
| ordem | INT | Sim | Inteiro positivo | Ordem de exibição no formulário. | Administrador (RF-055) |

### opcao_campo

Opção de um Campo do tipo `LISTA`.

| Atributo | Tipo | Obrig. | Domínio | Regras | Origem |
|---|---|---|---|---|---|
| id (PK) | INT | Sim | Inteiro positivo | Gerado automaticamente. | Sistema |
| campo_id (FK) | INT | Sim | `campo_modelo.id` | Usada só quando o tipo do Campo é `LISTA`, que exige pelo menos uma opção. Validado na aplicação. | Administrador (RF-055) |
| valor | VARCHAR(100) | Sim | Texto até 100 caracteres | Único dentro do Campo. | Administrador (RF-055) |
| ordem | INT | Sim | Inteiro positivo | Ordem de exibição. | Administrador (RF-055) |

### atendimento

Encontro realizado entre Psicólogo e Cliente/paciente. Pode ter origem em um Agendamento ou ser avulso.

| Atributo | Tipo | Obrig. | Domínio | Regras | Origem |
|---|---|---|---|---|---|
| id (PK) | INT | Sim | Inteiro positivo | Gerado automaticamente. | Sistema |
| agendamento_id (FK) | INT | Não | `agendamento.id`, único | Nulo em Atendimento avulso. Cada Agendamento origina no máximo um Atendimento. O Agendamento de origem deve estar `AGENDADO` ou `CONFIRMADO` ao registrar o Atendimento, e passa a `REALIZADO` (RN-051, RN-037). | Psicólogo (RF-046) |
| psicologo_id (FK) | INT | Sim | `psicologo.usuario_id` | Com Agendamento de origem, deve ser o do Agendamento. Exige Vínculo ativo (RN-036). | Psicólogo (RF-046) |
| cliente_id (FK) | INT | Sim | `cliente_paciente.id` | Com Agendamento de origem, deve ser o do Agendamento. | Psicólogo (RF-046) |
| tipo_atendimento_id (FK) | INT | Sim | `tipo_atendimento.id` | A Área do Atendimento vem do Tipo, e deve ser uma das Áreas do Psicólogo. O Atendimento pertence a uma única Área (PR-03, RN-036). | Psicólogo (RF-046) |
| data_hora | DATETIME | Sim | Data e hora | Data e hora do encontro (RF-046). | Psicólogo (RF-046) |

### registro_atendimento

Descrição conceitual de um Atendimento, preenchida pelo Psicólogo conforme o Modelo vigente da Área.

| Atributo | Tipo | Obrig. | Domínio | Regras | Origem |
|---|---|---|---|---|---|
| id (PK) | INT | Sim | Inteiro positivo | Gerado automaticamente. | Sistema |
| atendimento_id (FK) | INT | Sim | `atendimento.id` | — | Psicólogo (RF-047) |
| modelo_id (FK) | INT | Sim | `modelo_registro.id` | Preserva a Versão do Modelo com que o Registro foi criado (RN-046). O Modelo deve ser da Área do Tipo de atendimento. | Sistema (RF-058) |
| data_hora | DATETIME | Sim | Data e hora | — | Sistema |

Regras da tabela: somente o Psicólogo do Atendimento preenche e altera o Registro (RN-039); Registros não são excluídos e toda alteração é auditada (RN-042). O conteúdo é Informação restrita, exceto os Campos classificados como administrativos (RN-038). Todo acesso a Informação restrita é registrado na Auditoria (RF-053).

### valor_campo

Valor de um Campo em um Registro de atendimento.

| Atributo | Tipo | Obrig. | Domínio | Regras | Origem |
|---|---|---|---|---|---|
| registro_id (PK, FK) | INT | Sim | `registro_atendimento.id` | — | Psicólogo (RF-047) |
| campo_id (PK, FK) | INT | Sim | `campo_modelo.id` | O Campo deve pertencer ao mesmo Modelo do Registro. Validado na aplicação. | Psicólogo (RF-047) |
| valor | TEXT | Cond. | Texto compatível com o tipo do Campo | Obrigatório se o Campo é obrigatório (RN-049). Validado conforme o tipo e a obrigatoriedade (RF-059). Em campo do tipo `LISTA`, deve ser uma das opções. | Psicólogo (RF-047) |
| disponibilizado | BOOLEAN | Sim | Verdadeiro ou falso; padrão falso | Verdadeiro quando o Psicólogo do Atendimento disponibiliza o valor ao Cliente/paciente (RN-041, RF-051). Só ele altera (RN-039) e cada alteração é auditada (RN-042). O Cliente/paciente consulta apenas valores disponibilizados (RF-052). | Psicólogo (RF-051) |

---

## Regras gerais de exclusão

- Dados de negócio e clínicos nunca são excluídos: usa-se inativação (`status`, `ativo`, `ativa`, `situacao`) ou remoção lógica.
- As chaves estrangeiras usam `ON DELETE RESTRICT`, exceto `token_usuario` (`CASCADE`).
- `registro_auditoria` não admite edição nem exclusão (RN-010): a aplicação tem só `INSERT` e `SELECT` nessa tabela.
