# Parte 4 — Modelagem do comportamento (Função 3)

**Objetivo.** Mostrar como o sistema se comporta ao longo do tempo: quem troca mensagens com quem (sequência e comunicação), como o trabalho flui entre responsáveis (atividades) e como a Situação do Agendamento muda (estados).

**Como ler.** Os nomes de objetos e mensagens são os do diagrama de classes de domínio (Parte 3). Cada mensagem corresponde a uma operação de uma classe; a conferência está na seção 7.2. Os requisitos e as regras citados em cada diagrama estão na matriz de rastreabilidade (Parte 7).

**Relação com o sistema.** Os cinco diagramas cobrem os casos de uso mais ligados ao núcleo da Plataforma: criar Agendamento (UC-19), consultar Histórico (UC-27) e preencher Registro de atendimento (UC-26), o caso que exercita as decisões DEC-01 e DEC-03.

## 4.1 Diagrama de comunicação — UC-26 Preencher Registro de atendimento

> **[Inserir figura: Diagrama de comunicação (UC-26)]**

#### Objetivo

Mostrar como os objetos colaboram, por meio de mensagens numeradas, para o Psicólogo abrir o formulário do Modelo de registro da Área e salvar o Registro de atendimento.

#### Cenário

A Psicóloga Julia (ACT-02), com Vínculo ativo com o cliente, abre o formulário do Modelo da Área e salva o Registro.

#### Requisitos relacionados

RF-047, RF-058, RF-059, RF-012, RF-053 | Caso de uso: UC-26 | Decisões: DEC-01 (Modelos por Área), DEC-03 (acesso por Perfil × Vínculo × Classificação)

#### Objetos (nomes do diagrama de classes de domínio)

- julia:Psicologo (ator)
- :ServicoAtendimento «controle» (camada de aplicação, não é classe de domínio)
- :PoliticaDeAcesso
- :Vinculo
- :ModeloRegistro (a versão é o atributo `versao`; não há classe de versão)
- :CampoModelo
- :Atendimento
- :RegistroAtendimento
- :RegistroAuditoria

#### Mensagens (ordem de execução) e operação correspondente

| Nº | Mensagem | Objeto que recebe | Operação na classe |
| --- | --- | --- | --- |
| 1 | abrirFormulario(atendimentoId) | ServicoAtendimento | controlador (aplicação) |
| 1.1 | autorizar(usuário, operação, alvo) | PoliticaDeAcesso | autorizar ✔ |
| 1.1.1 | estaAtivo() | Vinculo | estaAtivo ✔ |
| 1.2 | listarCampos() | ModeloRegistro | **não existe: incluir na classe** |
| 2 | salvarRegistro(atendimentoId, valores) | ServicoAtendimento | controlador (aplicação) |
| 2.1 | autorizar(usuário, operação, alvo) | PoliticaDeAcesso | autorizar ✔ |
| 2.2 | validar(valor) [para cada Campo] | CampoModelo | validar ✔ |
| 2.3 | «create» RegistroAtendimento | RegistroAtendimento | criação do objeto, sem operação |
| 2.4 | preencher(campo, valor) [para cada Campo] | RegistroAtendimento | preencher ✔ |
| 2.5 | registrar(r) | Atendimento | registrar ✔ |
| 2.6 | registrar(acao, entidade, resultado) | RegistroAuditoria | registrar ✔ |

#### Regras de consistência

- Cada mensagem corresponde a uma operação da classe do objeto que a recebe (conferir tabela acima).
- Retornos omitidos de propósito.
- Coerente com o diagrama de sequência do mesmo UC-26.

## 4.2 Diagrama de sequência — UC-26 Preencher Registro de atendimento

> **[Inserir figura: Diagrama de sequência (UC-26)]**

#### Objetivo

Mostrar, ao longo do tempo, a troca de mensagens entre os objetos para o Psicólogo abrir o formulário do Modelo de registro da Área e salvar o Registro de atendimento, incluindo retornos e fluxos alternativos.

#### Cenário

A Psicóloga Julia (ACT-02), com Vínculo ativo com o cliente, abre o formulário do Modelo da Área e salva o Registro.

#### Requisitos relacionados

RF-047, RF-058, RF-059, RF-012, RF-053 | Caso de uso: UC-26 | Decisões: DEC-01, DEC-03

#### Ferramenta

Mermaid (arquivo .mmd). Para editar no draw.io: Arrange → Insert → Advanced → Mermaid e colar o conteúdo.

#### Linhas de vida (nomes do diagrama de classes de domínio)

julia:Psicologo (ator), :ServicoAtendimento «controle», :PoliticaDeAcesso, :Vinculo, :ModeloRegistro, :CampoModelo, :Atendimento, :RegistroAtendimento (criado durante o fluxo), :RegistroAuditoria

#### Fluxo

**Abrir formulário**

1. abrirFormulario(atendimentoId)
2. autorizar(usuário, operação, alvo) na PoliticaDeAcesso, que consulta Vinculo.estaAtivo()
3. [alt autorizado] ModeloRegistro.listarCampos() → devolve o formulário
4. [alt negado] devolve acesso negado

**Salvar registro**
5\. salvarRegistro(atendimentoId, valores)
6\. autorizar(usuário, operação, alvo)
7\. [alt autorizado] [loop para cada Campo] CampoModelo.validar(valor)
8\. [alt valores válidos] «create» RegistroAtendimento → [loop] preencher(campo, valor) → Atendimento.registrar(r) → RegistroAuditoria.registrar(acao, entidade, resultado) → registro salvo
9\. [alt valores inválidos] devolve lista de erros
10\. [alt negado] devolve acesso negado

#### Elementos UML usados

Linhas de vida, ator, mensagens síncronas, retornos tracejados, barras de ativação, criação de objeto («create»), fragmentos alt e loop.

#### Regras de consistência

- Mesmos objetos e mensagens do diagrama de comunicação do UC-26.
- Cada mensagem corresponde a uma operação existente no diagrama de classes, exceto listarCampos() em ModeloRegistro (pendência abaixo).
- A criação do RegistroAtendimento é criação de objeto e não precisa de operação própria.

#### Pontos para decidir

- Auditar também tentativas de acesso negado? (verificar RF-012 e RF-053)
- Mostrar a consulta ao Vinculo também no salvamento, ou manter só no 1.1.1?

## 4.3 Diagrama de sequência — UC-19 Criar Agendamento

> **[Inserir figura: Diagrama de sequência (UC-19)]**

**Objetivo.** Mostrar, ao longo do tempo, as mensagens trocadas para o Psicólogo ou o Atendente criar um Agendamento.

**Como ler.** Segue o mesmo fluxo do diagrama de atividades da seção 4.4 (autorizar, verificar Vínculo ativo, verificar conflito, criar o Agendamento ligado ao Vínculo e notificar por e-mail), agora com as linhas de vida dos objetos.

**Relação com o sistema.** Realiza RF-038, RF-039 e RF-043 (UC-19), com as regras RN-029, RN-030, RN-031 e RN-035.

## 4.4 Diagrama de sequência — UC-27 Consultar Histórico

> **[Inserir figura: Diagrama de sequência (UC-27)]**

**Objetivo.** Mostrar a troca de mensagens para consultar o Histórico de atendimentos, com a autorização por Perfil, Vínculo e Classificação.

**Como ler.** Linhas de vida e mensagens usam os nomes das classes da Parte 3; a decisão de quem vê cada Campo vem da PoliticaDeAcesso.

**Relação com o sistema.** Realiza RF-049, RF-050 e RF-060 (UC-27) e as decisões DEC-01 e DEC-03.

## 4.5 Diagrama de atividades — UC-19 Criar Agendamento

> **[Inserir figura: Diagrama de atividades (UC-19)]**

#### Objetivo

Mostrar o fluxo de trabalho para criar um Agendamento, com responsáveis por raia, decisões, fluxos alternativos e atividades paralelas.

#### Caso de uso

UC-19 Criar Agendamento (Psicólogo ou Atendente). Usar "Agendamento" (a reserva) e não "atendimento" (o encontro), conforme o glossário.

#### Requisitos relacionados

RF-038, RF-039, RF-043 | RN-029, RN-030, RN-031 ‡, RN-033 ‡, RN-035 | RNF-012, RNF-013

#### Ferramenta

draw.io (arquivo .drawio), pelas raias e pelas barras de fork/join.

#### Raias

1. Psicólogo / Atendente
2. Sistema
3. Serviço externo (e-mail)

#### Fluxo principal

1. Início → Selecionar Psicólogo e Cliente/paciente
2. Verificar Permissão (PoliticaDeAcesso, RN-033) → [decisão] Autorizado?
3. Verificar Vínculo ativo e Cliente/paciente ativo (RN-031) → [decisão] Válido?
4. Exibir horários livres da Disponibilidade (RF-038)
5. Escolher horário livre
6. Verificar conflito de horário (RN-029, RN-030, RF-039) → [decisão] Há conflito?
7. Criar Agendamento ligado ao Vínculo ativo, Situação = Agendado (atômico, RNF-012)
8. Fork: em paralelo
   - Exibir confirmação ao usuário
   - Enviar e-mail ao Cliente/paciente (RF-043, RN-035; reenviar até 3x se falhar) → Registrar resultado de cada tentativa em RegistroAuditoria (RNF-013)
9. Join → Fim

#### Decisões do grupo

- O resultado do envio do e-mail é registrado em RegistroAuditoria (a classe já existe e tem o atributo `resultado`), sem criar classe nova. Há uma linha por tentativa, e não só o resultado final: assim se sabe depois que o e-mail falhou duas vezes antes de passar.
- O Agendamento guarda o vínculo (vinculo_id) do Vínculo verificado no passo 3 (RN-031). O passo 7 reflete isso, em coerência com o diagrama de classes (Agendamento → Vinculo, realizadoSob), o DER e o DDL.

#### Fluxos alternativos

- Não autorizado: exibir acesso negado → fim
- Vínculo ou cadastro inválido: informar → fim
- Há conflito: informar conflito → volta a "Escolher horário livre"
- Falha no e-mail: não desfaz o Agendamento; reenvia até 3 vezes e registra cada tentativa

#### Elementos UML usados

Nó inicial, nós de ação, nós de decisão com guardas, partições (raias), fork e join, laço de retorno, nós finais.

#### Regras de consistência

- Cada ação deve corresponder a uma operação ou mensagem do modelo (autorizar na PoliticaDeAcesso, enviar no ServicoEmail, registrar no RegistroAuditoria).
- Nomes seguem o glossário do domínio.
- O fluxo de confirmar e cancelar não está aqui: vai para o diagrama de estados do Agendamento (RN-028).

#### Pontos para confirmar com o professor

- RN-031 ‡ (Agendamento exige Vínculo ativo) e RN-033 ‡ (Atendente pode agendar, confirmar e cancelar) são decisões assumidas.
- O limite de 3 reenvios do e-mail (RNF-013) é um valor † a validar.

## 4.6 Diagrama de estados — Situação do Agendamento

> **[Inserir figura: Diagrama de estados do Agendamento]**

#### Objetivo

Mostrar o ciclo de vida da Situação do Agendamento: estados possíveis, eventos que causam as transições e o que o sistema faz em cada uma.

#### Classe de origem

Agendamento (atributo Situação, enumeração StatusAgendamento). Casos de uso envolvidos: UC-19 Criar, UC-20 Confirmar, UC-21 Cancelar, UC-22 Registrar Situação do Agendamento.

#### Requisitos relacionados

RF-038, RF-040, RF-041, RF-042, RF-043 | RN-028, RN-029, RN-032

#### Ferramenta

Mermaid (arquivo .mmd), com layout ELK (setas perpendiculares e cantos arredondados). Para editar no draw.io: Arrange → Insert → Advanced → Mermaid.

#### Estados

- Agendado (inicial)
- Confirmado
- Cancelado (final)
- Realizado (final)
- Faltou (final)

#### Transições

| De | Evento (operação de Agendamento) | Para | Ação |
| --- | --- | --- | --- |
| início | criação do objeto (RF-038), sem operação própria | Agendado | notificar o Cliente/paciente (RF-043) |
| Agendado | confirmar() (RF-040) | Confirmado | |
| Agendado | cancelar() (RF-041) | Cancelado | registrar autor e data; notificar (RF-043) |
| Agendado | marcarRealizado() (RF-042) | Realizado | |
| Agendado | marcarFaltou() (RF-042) | Faltou | |
| Confirmado | cancelar() (RF-041) | Cancelado | registrar autor e data; notificar (RF-043) |
| Confirmado | marcarRealizado() (RF-042) | Realizado | |
| Confirmado | marcarFaltou() (RF-042) | Faltou | |

#### Regras

- RN-028: Cancelado, Realizado e Faltou são estados finais; não há volta.
- RN-029: o Agendamento não cancelado ocupa o horário da Disponibilidade.
- RN-032: o cancelamento só ocorre antes da realização e registra quem cancelou e quando.

#### Consistência com o diagrama de classes (conferida)

- confirmar, cancelar, marcarRealizado e marcarFaltou são operações da classe Agendamento.
- A criação do Agendamento é a criação do objeto e não precisa de operação própria.
- Os cinco estados devem coincidir com os valores de StatusAgendamento do dicionário de dados.

#### Pontos para decidir

- Exigir condição de tempo para Realizado e Faltou (por exemplo, só após o horário)? Os requisitos atuais não pedem; se o grupo quiser, criar uma RN nova.
- O Cancelado guarda motivo? O modelo relacional já exige motivo, autor e data no cancelamento (RN-032); conferir se o rótulo da transição deve citar o motivo.

