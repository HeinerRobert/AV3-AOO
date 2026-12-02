# Parte 7 — Rastreabilidade e consistência (Função 5)

**Objetivo.** Garantir que requisitos, casos de uso, regras, modelos e diagramas descrevam o mesmo produto, sem ID órfão e sem contradição.

**Como ler.** A seção 7.1 resume a cobertura. A 7.2 lista as conferências feitas entre artefatos. A 7.3 liga RNF a características de qualidade. A 7.4 traz a matriz RF → UC → HU → CA → diagramas. A planilha `Matriz_de_Rastreabilidade_AV3.xlsx` tem a versão completa, com classes, tabelas e componentes.

**Relação com o sistema.** É a prova de que as Partes 1 a 6 se encaixam. As lacunas que restam estão em 7.5, com o dono de cada uma.

## 7.1 Cobertura

| Indicador | Com | Total | % |
|---|---|---|---|
| RF com caso de uso (RF-012 é nota no diagrama, por decisão do grupo) | 60 | 60 | 100% |
| RF com história de usuário | 26 | 60 | 43% |
| RF com critério de aceite | 26 | 60 | 43% |
| RF com teste conceitual | 0 | 60 | 0% |
| RNF com característica de qualidade (QC) | 21 | 21 | 100% |
| Casos de uso | 31 | 31 | 100% listados |

## 7.2 Conferências entre artefatos

| # | Conferência | Resultado |
|---|---|---|
| 1 | Mensagens da sequência e da comunicação do UC-26 existem como operações das classes (autorizar, estaAtivo, listarCampos, validar, preencher, registrar em Atendimento, registrar em RegistroAuditoria) | Conforme. `listarCampos()` foi incluída em ModeloRegistro pela Função 2 |
| 2 | Estados do diagrama de estados = valores de StatusAgendamento no dicionário (AGENDADO, CONFIRMADO, CANCELADO, REALIZADO, FALTOU) e operações confirmar, cancelar, marcarRealizado, marcarFaltou existem em Agendamento | Conforme |
| 3 | Atividades UC-19: Agendamento ligado ao Vínculo (vinculo_id) | Conforme com classes, DER, modelo relacional e DDL (chave estrangeira composta) |
| 4 | DEC-04 (Atendimento guarda ou não o vinculo_id) | Decidida pela Função 2: Atendimento não guarda. O cartão "Etapa 1" do Trello ainda aparece como aberta e deve ser atualizado |
| 5 | Contagens: 22 classes, 19 persistentes e 3 tabelas associativas = 22 tabelas | Conforme. O DDL tem 22 tabelas, 31 chaves estrangeiras e 20 CHECKs, e o roteiro de testes tem 30 testes (10 válidos e 20 violações), todos conferidos por script |
| 6 | Componentes M1 a M7 cobrem RF-001 a RF-060 sem sobreposição (RF-012 fica em Serviço de Autorização) | Conforme |
| 7 | RN-031 e RN-033 (marcadas com ‡) estão refletidas no diagrama de atividades do UC-19 e no modelo (vinculo_id no Agendamento) | Conforme; continuam como decisões a confirmar com o professor |
| 8 | Atores dos casos de uso = 5 atores do DEC-02 | **Não conforme**: UC-03 usa "Usuário pendente" e UC-30 usa "sistema" |
| 9 | Dependências sem ciclos entre componentes (regra de consistência 9) | Conforme na tabela; a interface do M3 para o M5 (DEC-08, RN-050) não está desenhada |

## 7.3 Requisitos não funcionais × características de qualidade

| RNF | Módulo | QC | Requisito |
|---|---|---|---|
| RNF-001 | M1 | QC-02 | A Senha deve ser guardada apenas com hash irreversível e salt; nunca exibida, registrada ou enviada em texto puro, nem ao Administrador. |
| RNF-002 | M1 | QC-02 | Toda comunicação entre navegador e sistema deve usar canal criptografado (TLS). |
| RNF-003 | M1 | QC-02 | A Sessão deve expirar após 30 minutos de inatividade. |
| RNF-004 | M1 | QC-04 | Toda verificação de Permissão deve passar por um único serviço de autorização, sem regras de acesso duplicadas nos outros módulos. |
| RNF-005 | M2 | QC-09 | O painel geral deve carregar em até 3 segundos com até 10.000 cadastros. |
| RNF-006 | M2 | QC-09 | A consulta à Auditoria filtrada por período deve responder em até 3 segundos. |
| RNF-007 | M3 | QC-06, QC-07 | Ações difíceis de desfazer (inativar Psicólogo, encerrar ou transferir Vínculo) devem pedir confirmação explícita antes de executar; a… |
| RNF-008 | M3 | QC-05 | Criar uma nova Área de Atuação com seus Tipos de atendimento deve ser possível só por configuração, sem alteração de código. |
| RNF-009 | M4 | QC-06 | Os formulários de cadastro devem validar campos obrigatórios e formatos antes de gravar e indicar a mensagem de erro no campo… |
| RNF-010 | M4 | QC-02 | Os dados pessoais do Cliente/paciente devem ser tratados como dados sensíveis (LGPD, RE-07), coletando apenas o necessário ao cadastro. |
| RNF-011 | M5 | QC-09 | A Agenda do dia deve carregar em até 2 segundos †. |
| RNF-012 | M5 | QC-03 | A criação de Agendamento deve ser atômica: duas solicitações simultâneas para o mesmo horário resultam em apenas um Agendamento. |
| RNF-013 | M5 | QC-03, QC-08 | A falha no envio de e-mail não deve impedir o Agendamento; o sistema tenta reenviar até 3 vezes † e registra o resultado. |
| RNF-014 | M5 | QC-06 | A interface deve funcionar em desktop e dispositivos móveis, em português do Brasil (PR-09). |
| RNF-015 | M6 | QC-09 | A consulta ao Histórico e ao Registro de atendimento deve responder em até 2 segundos. |
| RNF-016 | M6 | QC-02, QC-03 | Se o acesso a Informação restrita não puder ser registrado na Auditoria, o sistema deve negar o acesso. |
| RNF-017 | M7 | QC-05 | Criar uma nova Área de Atuação com seu Modelo de registro deve ser possível só por configuração, sem alterar código nem a estrutura do… |
| RNF-018 | M7 | QC-04, QC-05 | Incluir um novo tipo de Campo deve exigir apenas uma nova classe de validação e o registro do novo tipo, sem modificar as classes de… |
| RNF-019 | M7 | QC-09 | Um Modelo com até 50 Campos deve abrir para preenchimento em até 2 segundos. |
| RNF-020 | M1 | QC-06, QC-07 | O Bloqueio manual de um Usuário deve pedir confirmação explícita antes de executar, identificando o Usuário que será bloqueado. |
| RNF-021 | M5 | QC-06, QC-07 | O Cancelamento manual de um Agendamento deve pedir confirmação explícita antes de executar. |

## 7.4 Matriz RF → caso de uso → história → critério → diagramas

| RF | Módulo | UC | HU | CA | Diagramas de comportamento |
|---|---|---|---|---|---|
| RF-001 | M1 | UC-01 | HU-001 | CA-001 a CA-002 | — |
| RF-002 | M1 | UC-02 | HU-001 | CA-003 a CA-004 | — |
| RF-003 | M1 | UC-06 | HU-002 | CA-005 | — |
| RF-004 | M1 | UC-03 | HU-003 | CA-007 | — |
| RF-005 | M1 | UC-04 | HU-004 | CA-009 | — |
| RF-006 | M1 | UC-05 | HU-005 | CA-010 | — |
| RF-007 | M1 | UC-06 | HU-006 | CA-011 | — |
| RF-008 | M1 | UC-01 | HU-007 | CA-012 | — |
| RF-009 | M1 | UC-07 | HU-008 | CA-014 | — |
| RF-010 | M1 | UC-07 | HU-009 | CA-015 | — |
| RF-011 | M1 | UC-07 | HU-010 | CA-016 | — |
| RF-012 | M1 | nota (RF-012) | HU-011 | CA-017 | Comunicação UC-26; Sequência UC-26 |
| RF-013 | M2 | UC-08 | HU-012 | CA-028 | — |
| RF-014 | M2 | UC-08 | HU-013 | CA-029 | — |
| RF-015 | M2 | UC-08 | HU-014 | CA-030 | — |
| RF-016 | M2 | UC-09 | HU-015 | CA-031 | — |
| RF-017 | M2 | UC-09 | HU-015 | CA-032 | — |
| RF-018 | M3 | UC-10 | HU-016 | CA-038 | — |
| RF-019 | M3 | UC-10 | HU-017 | CA-039 | — |
| RF-020 | M3 | UC-11 | HU-018 | CA-040 | — |
| RF-021 | M3 | UC-12 | HU-019 a HU-020 | CA-041 | — |
| RF-022 | M3 | UC-13 | HU-021 | CA-042 | — |
| RF-023 | M3 | UC-13 | HU-022 | CA-043 | — |
| RF-024 | M3 | UC-14 | HU-023 | CA-044 | — |
| RF-025 | M3 | UC-14 | HU-024 | CA-045 | — |
| RF-026 | M3 | UC-15 | HU-025 | CA-046 | — |
| RF-027 | M4 | UC-16 | — | — | — |
| RF-028 | M4 | UC-16 | — | — | — |
| RF-029 | M4 | UC-16 | — | — | — |
| RF-030 | M4 | UC-16 | — | — | — |
| RF-031 | M4 | UC-17 | — | — | — |
| RF-032 | M4 | UC-17 | — | — | — |
| RF-033 | M4 | UC-16 | — | — | — |
| RF-034 | M4 | UC-17 | — | — | — |
| RF-035 | M5 | UC-18 | — | — | — |
| RF-036 | M5 | UC-18 | — | — | — |
| RF-037 | M5 | UC-18 | — | — | — |
| RF-038 | M5 | UC-19 | — | — | Atividades UC-19; Sequência UC-19; Estados do Agendamento |
| RF-039 | M5 | UC-19 | — | — | Atividades UC-19; Sequência UC-19 |
| RF-040 | M5 | UC-20 | — | — | Estados do Agendamento |
| RF-041 | M5 | UC-21 | — | — | Estados do Agendamento |
| RF-042 | M5 | UC-22 | — | — | Estados do Agendamento |
| RF-043 | M5 | UC-24 | — | — | Atividades UC-19; Estados do Agendamento |
| RF-044 | M5 | UC-23 | — | — | — |
| RF-045 | M5 | UC-23 | — | — | — |
| RF-046 | M6 | UC-25 | — | — | — |
| RF-047 | M6 | UC-26 | — | — | Comunicação UC-26; Sequência UC-26 |
| RF-048 | M6 | UC-26 | — | — | — |
| RF-049 | M6 | UC-27 | — | — | Sequência UC-27 |
| RF-050 | M6 | UC-27 | — | — | Sequência UC-27 |
| RF-051 | M6 | UC-28 | — | — | — |
| RF-052 | M6 | UC-29 | — | — | — |
| RF-053 | M6 | UC-30 | — | — | Comunicação UC-26; Sequência UC-26 |
| RF-054 | M7 | UC-31 | — | — | — |
| RF-055 | M7 | UC-31 | — | — | — |
| RF-056 | M7 | UC-31 | — | — | — |
| RF-057 | M7 | UC-31 | — | — | — |
| RF-058 | M7 | UC-26 | — | — | Comunicação UC-26; Sequência UC-26 |
| RF-059 | M7 | UC-26 | — | — | Comunicação UC-26; Sequência UC-26 |
| RF-060 | M7 | UC-27 | — | — | Sequência UC-27 |

## 7.5 Lacunas e pendências com dono

| # | Pendência | Dono | Prioridade |
|---|---|---|---|
| 1 | HU e CA para RF-027 a RF-060 (M4 a M7) e testes conceituais por RF | Função 1 | Alta |
| 2 | Especificações textuais dos casos de uso UC-01 a UC-31 | Função 1 | Alta |
| 3 | Definir o tratamento de "Usuário pendente" (UC-03) e "sistema" (UC-30) frente aos 5 atores do DEC-02 | Função 1 | Alta |
| 4 | Marcar AJ-01 a AJ-04 como aceitos (os RF e RN já refletem os ajustes) | Função 1 | Média |
| 5 | Desenhar a interface M3 para M5 (cancelamento por fim ou transferência de Vínculo) no diagrama de componentes | Função 4 | Média |
| 6 | Textos de pacotes e implantação conferidos com as figuras; revisar 6.2 a 6.6 | Função 4 | Média |
| 7 | Descrição das sequências UC-19 e UC-27 conferida com as figuras | Função 3 | Média |
| 8 | Confirmar com o professor: RN-031 ‡, RN-033 ‡, limite de 3 reenvios (RNF-013 †) e prazo de guarda (RN-042) | Função 5 | Alta |
| 9 | Alinhar o anel de revisão: os cartões de Domínio dizem "Revisor: Função 3", e pelo PDF a Função 2 é revisada pela Função 1 | Função 5 | Média |
| 10 | Nota do diagrama de contexto diz FE-01 a FE-10, e o Escopo tem FE-01 a FE-11 | Função 1 | Baixa |
| 11 | Inserir as figuras dos diagramas das Partes 1, 2, 4 e 5 (marcadores neste documento) | Função 5 | Alta |

