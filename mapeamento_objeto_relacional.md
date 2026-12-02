# Mapeamento objeto-relacional

Liga o diagrama de classes de domínio (`diagrama_classes_dominio_v3`) ao modelo relacional (`modelo_relacional_v3`) e ao dicionário de dados (`dicionario_de_dados_v2`).

## Objetivo

Mostrar, para cada classe, atributo e associação do domínio, onde e como ele é guardado no banco MySQL, e explicar as decisões de mapeamento (herança, muitos-para-muitos, integridade e exclusão). Com isso, a equipe de implementação deriva as entidades persistentes e o banco sem reinterpretar o modelo.

## Como ler

- **Seção 1:** regras gerais de conversão (nomes, tipos, enumerações).
- **Seção 2:** cada classe e a tabela onde ela é guardada.
- **Seção 3:** cada atributo e a coluna correspondente.
- **Seção 4:** cada associação e a chave estrangeira (FK) ou tabela associativa que a implementa.
- **Seções 5 a 7:** decisões de herança, de muitos-para-muitos e de exclusão e inativação.

---

## 1. Regras gerais

| Domínio (classe) | Banco |
|---|---|
| Classe `NomeDaClasse` | Tabela `nome_da_classe` (snake_case, singular) |
| Atributo `camelCase` | Coluna `snake_case` |
| `int` | `INT` (`id` com `AUTO_INCREMENT`) |
| `String` | `VARCHAR(n)` com o tamanho do dicionário; `TEXT` em `valor_campo.valor` |
| `bool` | `BOOLEAN` |
| `Date` / `DateTime` | `DATE` / `DATETIME` |
| Enumeração (`StatusUsuario`, `TipoCampo` etc.) | `VARCHAR` com `CHECK IN (...)`; valores no dicionário |
| Operações (`autenticar()`, `cancelar()`...) | Não vão ao banco: ficam na aplicação. Só viram `CHECK`, `UNIQUE` ou FK as regras que o banco consegue garantir |
| Classes de serviço e interfaces (`PoliticaDeAcesso`, `ServicoEmail`, `ValidadorCampo`) | Não são persistentes: não têm tabela |

Das 22 classes do diagrama, **19 são persistentes** (uma tabela cada). Somadas a **3 tabelas associativas** (seção 6), são as **22 tabelas** do modelo relacional.

---

## 2. Classe ↔ tabela

| Classe | Tabela | Observação |
|---|---|---|
| Usuario | `usuario` | Superclasse |
| Psicologo | `psicologo` | Subclasse de Usuario; PK = FK para `usuario` |
| Perfil | `perfil` | |
| Permissao | `permissao` | |
| Sessao | `sessao` | |
| TokenUsuario | `token_usuario` | |
| RegistroAuditoria | `registro_auditoria` | Só `INSERT` e `SELECT` (RN-010). Também guarda o resultado de cada tentativa de envio de Notificação por e-mail (RNF-013) |
| ClientePaciente | `cliente_paciente` | |
| AreaAtuacao | `area_atuacao` | |
| TipoAtendimento | `tipo_atendimento` | |
| Vinculo | `vinculo` | Classe de associação com atributos, por isso tabela própria |
| Disponibilidade | `disponibilidade` | |
| Agendamento | `agendamento` | |
| Atendimento | `atendimento` | |
| RegistroAtendimento | `registro_atendimento` | |
| ValorCampo | `valor_campo` | PK composta (registro, campo) |
| ModeloRegistro | `modelo_registro` | |
| CampoModelo | `campo_modelo` | |
| Opcao | `opcao_campo` | O nome da tabela mantém "campo" para deixar claro a que Campo a opção pertence |
| PoliticaDeAcesso | (nenhuma) | Serviço de domínio: decide acesso com Perfil, Vínculo e Classificação (DEC-03) |
| ServicoEmail | (nenhuma) | Interface do Serviço externo |
| ValidadorCampo | (nenhuma) | Interface de validação por tipo de Campo (RNF-018): cada tipo tem uma implementação, e `campo_modelo.tipo` guarda o tipo que escolhe a implementação |

---

## 3. Atributo ↔ coluna

As colunas `*_id` que vêm de associações estão na seção 4. Aqui estão os atributos da própria classe.

| Classe → tabela | Atributos → colunas |
|---|---|
| Usuario → `usuario` | `id`, `nome`, `email`, `identificador`, `senhaHash → senha_hash`, `status`, `tentativasFalhas → tentativas_falhas`, `criadoEm → criado_em` |
| Psicologo → `psicologo` | `(id de Usuario) → usuario_id`, `registroProfissional → registro_profissional`, `descricao`, `contato`, `ativo` |
| Perfil → `perfil` | `id`, `nome`, `ativo` |
| Permissao → `permissao` | `id`, `operacao`, `descricao` |
| Sessao → `sessao` | `id`, `inicio`, `fim`, `motivoEncerramento → motivo_encerramento` |
| TokenUsuario → `token_usuario` | `id`, `tipo`, `hash`, `expiraEm → expira_em`, `usadoEm → usado_em` |
| RegistroAuditoria → `registro_auditoria` | `id`, `dataHora → data_hora`, `acao`, `entidade`, `entidadeId → entidade_id`, `resultado`, `identificadorInformado → identificador_informado` |
| ClientePaciente → `cliente_paciente` | `id`, `nome`, `documento`, `dataNascimento → data_nascimento`, `contato`, `responsavelNome → responsavel_nome`, `responsavelContato → responsavel_contato`, `situacao` |
| AreaAtuacao → `area_atuacao` | `id`, `nome`, `ativa` |
| TipoAtendimento → `tipo_atendimento` | `id`, `nome`, `ativo` |
| Vinculo → `vinculo` | `id`, `dataInicio → data_inicio`, `dataFim → data_fim`, `motivoEncerramento → motivo_encerramento`, `situacao` |
| Disponibilidade → `disponibilidade` | `id`, `inicio`, `fim`, `ativa` |
| Agendamento → `agendamento` | `id`, `dataHoraInicio → data_hora_inicio`, `dataHoraFim → data_hora_fim`, `situacao`, `motivoCancelamento → motivo_cancelamento`, `canceladoEm → cancelado_em` |
| Atendimento → `atendimento` | `id`, `dataHora → data_hora` |
| RegistroAtendimento → `registro_atendimento` | `id`, `dataHora → data_hora` |
| ValorCampo → `valor_campo` | `valor`, `disponibilizado` |
| ModeloRegistro → `modelo_registro` | `id`, `nome`, `versao`, `ativo` |
| CampoModelo → `campo_modelo` | `id`, `nome`, `tipo`, `obrigatorio`, `classificacao`, `ordem` |
| Opcao → `opcao_campo` | `id`, `valor`, `ordem` |

**Colunas sem atributo na classe** (existem só por causa do banco, e não são dado de negócio):
- `vinculo.ativo_flag`, `agendamento.psicologo_id_ativo` e `agendamento.cliente_id_ativo`: colunas geradas (`STORED`) usadas em índices `UNIQUE` condicionais (um Vínculo ativo por par, e um Agendamento não cancelado por horário de início).

---

## 4. Associação ↔ chave estrangeira

| # | Associação (classe) | Multiplicidade | Implementação no banco |
|---|---|---|---|
| 1 | Usuario ◁ Psicologo (herança) | 1 — 0..1 | `psicologo.usuario_id` = PK e FK → `usuario(id)` (seção 5) |
| 2 | Usuario — Perfil | * — 1..* | Tabela associativa `usuario_perfil` |
| 3 | Perfil — Permissao | * — * | Tabela associativa `perfil_permissao` |
| 4 | Usuario — Sessao | 1 — 0..* | `sessao.usuario_id` NN, FK |
| 5 | Usuario ◆— TokenUsuario | 1 — 0..* | `token_usuario.usuario_id` NN, FK, **`ON DELETE CASCADE`** |
| 6 | RegistroAuditoria — Usuario | * — 0..1 | `registro_auditoria.usuario_id` FK, **nulo** em login com identificador inexistente (nesse caso vale `identificador_informado`) |
| 7 | ClientePaciente — Usuario (acesso de consulta) | 0..1 — 0..1 | `cliente_paciente.usuario_id` FK, UK, nulo |
| 8 | Psicologo — AreaAtuacao | * — 1..* | Tabela associativa `psicologo_area` |
| 9 | Psicologo — Vinculo | 1 — 0..* | `vinculo.psicologo_id` NN, FK → `psicologo(usuario_id)` |
| 10 | ClientePaciente — Vinculo | 1 — 0..* | `vinculo.cliente_id` NN, FK |
| 11 | Psicologo ◆— Disponibilidade | 1 — 0..* | `disponibilidade.psicologo_id` NN, FK (sem `CASCADE`, ver seção 7) |
| 12 | AreaAtuacao ◆— TipoAtendimento | 1 — 0..* | `tipo_atendimento.area_id` NN, FK |
| 13 | Agendamento — Psicologo | * — 1 | `agendamento.psicologo_id` NN, FK |
| 14 | Agendamento — ClientePaciente | * — 1 | `agendamento.cliente_id` NN, FK |
| 15 | Agendamento — Disponibilidade | * — 1 | **FK composta** `(disponibilidade_id, psicologo_id)` → `disponibilidade(id, psicologo_id)`: a Disponibilidade é do mesmo Psicólogo (RN-029) |
| 16 | Agendamento — Vinculo | * — 1 | **FK composta** `(vinculo_id, psicologo_id, cliente_id)` → `vinculo(id, psicologo_id, cliente_id)`: o Vínculo é do mesmo par (RN-031) |
| 17 | Agendamento — Usuario (canceladoPor) | * — 0..1 | `agendamento.cancelado_por_id` FK, nulo |
| 18 | Agendamento — Atendimento (origina) | 0..1 — 0..1 | `atendimento.agendamento_id` UK, nulo, com **FK composta** `(agendamento_id, psicologo_id, cliente_id)` → `agendamento(id, psicologo_id, cliente_id)` |
| 19 | Atendimento — Psicologo | * — 1 | `atendimento.psicologo_id` NN, FK |
| 20 | Atendimento — ClientePaciente | * — 1 | `atendimento.cliente_id` NN, FK |
| 21 | Atendimento — TipoAtendimento | * — 1 | `atendimento.tipo_atendimento_id` NN, FK (a Área do Atendimento vem do Tipo) |
| 22 | Atendimento ◆— RegistroAtendimento | 1 — 0..* | `registro_atendimento.atendimento_id` NN, FK |
| 23 | RegistroAtendimento ◆— ValorCampo | 1 — 0..* | `valor_campo.registro_id`, parte da PK, FK |
| 24 | ValorCampo — CampoModelo | * — 1 | `valor_campo.campo_id`, parte da PK, FK |
| 25 | RegistroAtendimento — ModeloRegistro | * — 1 | `registro_atendimento.modelo_id` NN, FK (preserva a versão, RN-046) |
| 26 | ModeloRegistro — AreaAtuacao | * — 1 | `modelo_registro.area_id` NN, FK |
| 27 | ModeloRegistro ◆— CampoModelo | 1 — 1..* | `campo_modelo.modelo_id` NN, FK |
| 28 | CampoModelo ◆— Opcao | 1 — 0..* | `opcao_campo.campo_id` NN, FK |

**Composição (◆) no banco.** A composição vira FK obrigatória (NN). Ela **não** vira `ON DELETE CASCADE`, porque dados de negócio nunca são apagados. A única exceção é `token_usuario`, que é dado de apoio sem valor histórico.

**Mínimos "1..*".** O banco não garante "pelo menos um" (Usuário com 1 Perfil, Psicólogo com 1 Área, Modelo com 1 Campo): são regras da aplicação, listadas no modelo relacional.

---

## 5. Herança: Usuario e Psicologo

**Estratégia: tabela por subclasse (joined).** A tabela `usuario` guarda o que é comum, e `psicologo` guarda só o que é do Psicólogo, usando `usuario_id` como PK e FK ao mesmo tempo.

**Por que essa e não as outras:**
- **Tabela única com coluna discriminadora:** deixaria `registro_profissional`, `descricao` e `contato` nulos para todo Usuário que não é Psicólogo.
- **Tabela só para a subclasse concreta (duplicando os campos de usuário):** quebraria as FKs de `sessao`, `token_usuario` e `registro_auditoria`, que apontam para `usuario`.

**Administrador, Atendente e Cliente/paciente não são subclasses.** São Perfis (RN-008), ligados ao Usuário por `usuario_perfil`. Só o Psicólogo tem atributos e comportamento próprios, o que justifica a herança.

**Leitura:** para obter um Psicólogo completo, junta-se `psicologo` com `usuario` por `usuario_id = id`. As tabelas que se relacionam com o Psicólogo (`vinculo`, `disponibilidade`, `agendamento`, `atendimento`, `psicologo_area`) apontam para `psicologo(usuario_id)`.

---

## 6. Muitos-para-muitos e classe de associação

| Relação | Solução | PK |
|---|---|---|
| Usuario — Perfil | `usuario_perfil` | (`usuario_id`, `perfil_id`) |
| Perfil — Permissao | `perfil_permissao` | (`perfil_id`, `permissao_id`) |
| Psicologo — AreaAtuacao | `psicologo_area` | (`psicologo_id`, `area_id`) |
| Psicologo — ClientePaciente | Classe de associação `Vinculo` vira a tabela `vinculo` | `id` (um par pode ter vários Vínculos ao longo do tempo, mas só um ativo, por `UNIQUE` com `ativo_flag`) |
| RegistroAtendimento — CampoModelo | `valor_campo`, que carrega o `valor` e o `disponibilizado` | (`registro_id`, `campo_id`) |

As três primeiras não têm coluna além da chave. As duas últimas são associações com atributos próprios, por isso viram tabelas com dados.

---

## 7. Integridade referencial, exclusão e inativação

**Regra geral:** nada de negócio ou clínico é apagado. Todas as FKs usam `ON DELETE RESTRICT`, exceto `token_usuario` (`CASCADE`).

| Entidade | Como "sai de uso" |
|---|---|
| `usuario` | `status = BLOQUEADO` (a RN-002 só tem Pendente, Ativo e Bloqueado) |
| `psicologo` | `ativo = FALSE`, só sem Vínculo ativo (RN-020) |
| `perfil` | `ativo = FALSE`, só sem Usuário ativo nele (RN-008) |
| `cliente_paciente` | `situacao = INATIVO` (RN-026) |
| `area_atuacao`, `tipo_atendimento`, `modelo_registro` | `ativa` / `ativo = FALSE`; os registros existentes são preservados (RN-021, RF-057) |
| `vinculo` | `situacao = ENCERRADO` com `data_fim` e `motivo_encerramento` |
| `disponibilidade` | `ativa = FALSE` (remoção lógica), porque Agendamentos antigos continuam apontando para ela |
| `agendamento` | `situacao = CANCELADO`, com motivo, quem e quando (RN-032) |
| `atendimento`, `registro_atendimento`, `valor_campo` | Nunca excluídos; toda alteração é auditada (RN-042) |
| `sessao` | Preservada; o fim é registrado em `fim` |
| `registro_auditoria` | Imutável: a aplicação tem só `INSERT` e `SELECT` (RN-010) |
| `token_usuario` | Único com `CASCADE` |
| Tabelas associativas | A associação desfeita (RF-010, RF-011, RF-023) remove a linha, e a mudança fica registrada na Auditoria |

**Integridade composta.** As FKs compostas dos itens 15, 16 e 18 impedem divergência entre Agendamento, Disponibilidade, Vínculo e Atendimento (mesmo Psicólogo, mesmo Cliente). O que o banco **não** verifica (situação do Vínculo, sobreposição de horários, validade dos valores) está no modelo relacional como regras da aplicação.
