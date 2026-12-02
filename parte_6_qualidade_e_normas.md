# Parte 6 — Qualidade e normas (Função 4)

> **Nota de integração.** O plano ISO/IEC 25010 (6.1) é o do Trello do grupo. As seções 6.2 a 6.6 foram redigidas na integração (Função 5) a partir das normas citadas, e devem ser revisadas pela Função 4 antes do envio. Onde a norma precisa ser consultada no texto oficial, está indicado.

**Objetivo.** Mostrar como a qualidade do produto e do processo é planejada e verificada, e quais normas sustentam cada decisão.

**Como ler.** A seção 6.1 liga cada característica de qualidade (QC) a uma meta verificável e ao artefato que a atende. As seções seguintes tratam da qualidade em uso, das normas retiradas e atuais, do processo de ciclo de vida e da autoavaliação do processo.

**Relação com o sistema.** Cada QC se liga a requisitos não funcionais (RNF) da Parte 2 e a decisões de modelagem das Partes 3 a 5; a tabela completa RNF → QC está na seção 7.3.

## 6.1 Plano de qualidade — ISO/IEC 25010:2023 (9 características)

| QC | Característica | Meta verificável | Artefato que atende |
|---|---|---|---|
| QC-01 | Adequação Funcional | 100% dos RF ligados a pelo menos 1 caso de uso; todo caso de uso ligado a um OBJ ou a um RF | Matriz de rastreabilidade (Parte 7) |
| QC-02 | Segurança | 100% dos acessos a Informação restrita validam Permissão e Vínculo; Senha nunca em texto puro; 100% das ações de gestão auditadas | PoliticaDeAcesso, RegistroAuditoria, dicionário de dados (senha_hash), componentes Autorização e Auditoria |
| QC-03 | Confiabilidade | Entidades com ciclo de vida (Usuário, Agendamento, Vínculo) têm estados e transições; fluxos de exceção previstos (conflito de horário, e-mail não entregue) | Diagrama de estados, diagrama de atividades UC-19 |
| QC-04 | Manutenibilidade | Classes com responsabilidade única; dependências entre pacotes sem ciclos; 0 classes sem operação | Diagrama de classes, OO e SOLID, diagrama de pacotes e de componentes |
| QC-05 | Flexibilidade | Nova Área de Atuação com seu Modelo de registro criada só por configuração, sem alterar o modelo de classes | ModeloRegistro, CampoModelo, Opcao (DEC-01), módulo M7 |
| QC-06 | Capacidade de Interação | Fluxos com prevenção de erro (validação antes de gravar, confirmação em ações difíceis de desfazer); mensagens claras ao Atendente e ao Psicólogo | Sequência UC-26 (lista de erros), atividades UC-19 |
| QC-07 | Proteção operacional | Riscos de uso indevido identificados (acesso por engano, cancelamento em massa, Bloqueio indevido) com mitigação modelada | RN-009 (último Administrador), RN-032 (cancelamento com motivo), RN-050 |
| QC-08 | Compatibilidade (operacional) | Integração com e-mail por interface única, substituível | Interface ServicoEmail, Gateway de E-mail (componentes) |
| QC-09 | Eficiência de desempenho | Consultas frequentes (Agenda do dia, Histórico) apoiadas por índices no modelo relacional | Modelo relacional e DDL (índices e chaves) |

O plano usa 9 características, acima do mínimo de 5 exigido.

## 6.2 Qualidade em uso — ISO/IEC 25019:2023

A ISO/IEC 25019:2023 (primeira edição, novembro de 2023) define o modelo de qualidade em uso, composto por três características com subcaracterísticas, que dependem de um **contexto de uso** especificado. O modelo trata de como o sistema se comporta quando pessoas o usam para atingir objetivos, e não só de propriedades do produto (ISO/IEC 25010). Os nomes das três características e das subcaracterísticas devem ser copiados do texto oficial da norma antes do envio.

**Contexto de uso da Plataforma.** Usuários: Administrador, Psicólogo, Atendente e Cliente/paciente (somente consulta). Tarefas centrais: criar e confirmar Agendamento, preencher Registro de atendimento, consultar Histórico e conceder acesso por Vínculo. Ambiente: navegador web em desktop e dispositivos móveis, em português do Brasil (PR-09).

| Aspecto de qualidade em uso (proposta) | Como seria medido na Plataforma | Requisito de origem |
|---|---|---|
| Concluir a tarefa com êxito | Agendamento criado sem conflito na primeira tentativa; Registro salvo sem erro de validação | RF-038, RF-039, RF-058, RF-059 |
| Esforço e erro de uso | Quantidade de campos obrigatórios vazios e de avisos de conflito por operação | RNF-012, QC-06 |
| Segurança percebida no uso | Nenhuma exibição de Informação restrita a quem não tem Vínculo; Auditoria com "quem" | RN-011, RF-012, RF-053 |
| Satisfação de Atendente e Psicólogo | Avaliação do fluxo de Agenda em validação com usuários (fora do escopo do dossiê) | OBJ do Documento de Visão |

As medidas são propostas de planejamento; a Plataforma é conceitual (FE-01) e não será executada.

## 6.3 Normas retiradas e normas atuais

| Norma anterior | Situação | Norma atual | Onde o dossiê usa |
|---|---|---|---|
| ISO/IEC 9126 (qualidade do produto de software) | Retirada | ISO/IEC 25010 (série SQuaRE) | Plano de qualidade 6.1 |
| ISO/IEC 25010:2011 | Substituída | ISO/IEC 25010:2023 (produto) e ISO/IEC 25019:2023 (qualidade em uso) | 6.1 e 6.2 |
| ISO/IEC 12207:2008 | Substituída | ISO/IEC/IEEE 12207:2017 | 6.4 |
| ISO/IEC 15504 (SPICE) | Retirada | Família ISO/IEC 33001 a 33099 (avaliação de processo) | 6.5 e 6.6 |
| IEEE 830-1998 (especificação de requisitos) | Substituída | ISO/IEC/IEEE 29148 (engenharia de requisitos) | Parte 2 (RF, RNF, RN) |

A situação de cada norma deve ser conferida no catálogo da ISO no dia do envio.

## 6.4 Ciclo de vida — ISO/IEC/IEEE 12207:2017

A norma organiza o ciclo de vida em grupos de processos. A tabela mostra onde cada processo aparece neste projeto.

| Processo (12207) | Evidência no projeto |
|---|---|
| Análise do negócio ou da missão | Documento de Visão (contexto, problemas, objetivos, escopo) |
| Definição de necessidades e requisitos das partes interessadas | Mapa de stakeholders e atores, glossário, HU e critérios de aceite |
| Definição de requisitos do sistema e do software | RF, RNF, RN e casos de uso (Parte 2) |
| Definição da arquitetura | Pacotes, componentes e implantação (Parte 5) |
| Definição do projeto (design) | Classes, DER, modelo relacional, sequência, atividades e estados (Partes 3 e 4) |
| Verificação e validação | Revisão cruzada em anel, testes do DDL (30 testes), matriz de rastreabilidade |
| Planejamento e avaliação do projeto | Quadro do Trello, cronograma e relatório de funções (Parte 8) |
| Gestão de decisões | Registro DEC-01 a DEC-08 no Trello e no dossiê |
| Gestão de configuração | Repositório Git com branches por função e versões dos artefatos |
| Garantia da qualidade | Plano ISO/IEC 25010 e revisão de consistência (Parte 7) |

## 6.5 Família ISO/IEC 330xx

A família 330xx trata da avaliação da capacidade de processos e substitui a ISO/IEC 15504. Papéis usados neste dossiê:

- **ISO/IEC 33001:** conceitos e terminologia da avaliação de processo.
- **ISO/IEC 33002:** requisitos para realizar a avaliação.
- **ISO/IEC 33003:** requisitos para estruturas de medição de processo.
- **ISO/IEC 33004:** requisitos para modelos de referência, de avaliação e de maturidade.
- **ISO/IEC 33020:** estrutura de medição da capacidade, com níveis de 0 a 5: Incompleto, Realizado, Gerenciado, Estabelecido, Previsível e Em otimização.

## 6.6 Autoavaliação do processo do grupo

Autoavaliação feita pelo grupo com a escala da ISO/IEC 33020, em processos do projeto. É uma avaliação interna, com evidências do próprio Trello e do repositório.

| Processo | Nível | Evidência | Para subir de nível |
|---|---|---|---|
| Requisitos | 2 Gerenciado | IDs estáveis (RF, RN, RNF), glossário, decisões registradas | HU/CA e testes para todos os RF |
| Modelagem do domínio | 2 Gerenciado | Artefatos versionados, dicionário e DDL testado (30 testes) | Revisão cruzada registrada no repositório |
| Comportamento | 1 Realizado | Cinco diagramas com objetivo e consistência descritos | Revisão do grupo feita e registrada |
| Arquitetura | 1 Realizado | Componentes descritos e sem ciclos | Texto de pacotes e implantação, interface M3 para M5 |
| Verificação | 1 Realizado | Matriz de rastreabilidade e revisão de consistência | Testes conceituais por RF |
| Gestão do projeto | 2 Gerenciado | Trello com listas por artefato, funções e relatório | Datas de marco no quadro |

