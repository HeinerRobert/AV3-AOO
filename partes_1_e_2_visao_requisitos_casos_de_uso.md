# Parte 1 — Visão, glossário, stakeholders e decisões (Função 1)

**Objetivo.** Delimitar o problema, o escopo e a linguagem do domínio antes da modelagem: quem usa a Plataforma, o que ela resolve e o que fica de fora.

**Como ler.** O Documento de Visão (1.1) conta o contexto e o escopo; o Glossário (1.2) fixa os termos que todo o dossiê usa; o Mapa de stakeholders e atores (1.3) diz quem interage com a Plataforma; o Diagrama de contexto (1.4) mostra a Plataforma e seu entorno; as decisões (1.5) registram as escolhas que moldam os modelos.

**Relação com o sistema.** É a base de tudo: os 5 atores definidos aqui aparecem nos casos de uso, e as decisões DEC-01 (modelos de registro por Área) e DEC-03 (acesso por Perfil, Vínculo e Classificação) orientam as Partes 3 a 5.

## 1.1 Documento de Visão

### 1.1.1 Contexto

Uma Organização reúne psicólogos clínicos, organizacionais, escolares, hospitalares, sociais, jurídicos, esportivos e de outras áreas. Cadastros, permissões, atendimentos, agenda e documentos estão em planilhas e ferramentas sem integração. Antes de contratar a construção do sistema, a Organização exige um projeto de modelagem que explique o comportamento esperado, represente Atores e processos, identifique objetos e responsabilidades, demonstre interações e proponha uma persistência coerente. O Dossiê é a ponte entre o problema e a futura implementação, e os requisitos são a sua primeira parte.

**Questão central:** como modelar uma Plataforma flexível (diferentes Áreas de Atuação) e segura, de modo que requisitos, regras, dados e critérios de qualidade descrevam o mesmo produto?

### 1.1.2 Problemas

| ID | Problema atual | Consequência |
|---|---|---|
| PB-01 | Cadastros de Usuários, Psicólogos e Clientes/pacientes espalhados em planilhas e ferramentas sem integração | Duplicidade, divergência de dados e retrabalho |
| PB-02 | Permissões informais: não há clareza de quem pode acessar cada informação | Acesso indevido a Informação restrita e risco ao sigilo profissional |
| PB-03 | Agenda, atendimentos e documentos desconectados | Conflitos de horário, Histórico incompleto, informação perdida |
| PB-04 | Falta de trilha de Auditoria e de proteção formal de Senhas | Incidentes não apuráveis, credenciais expostas |
| PB-05 | Entidades, relações e regras do domínio não explicitadas, ferramentas rígidas para as diferentes Áreas de Atuação | Sistema e banco de dados incompatíveis com o domínio; regras duplicadas |


### 1.1.3 Objetivos

| ID | Objetivo | Indicador de sucesso | Resolve |
|---|---|---|---|
| OBJ-01 | Centralizar Usuários, Psicólogos, Clientes/pacientes e Vínculos em uma base única | Indicador: 100% dos cadastros do escopo mantidos na Plataforma; 0 planilhas paralelas após a implantação | Resolve: PB-01 |
| OBJ-02 | Controlar quem acessa cada informação por Perfil, Vínculo e Classificação da informação | Indicador: 100% dos acessos a Informação restrita validam Permissão e Vínculo | Resolve: PB-02 |
| OBJ-03 | Integrar Agenda, Atendimento e Histórico em um único fluxo | Indicador: Todo Atendimento associado a um Cliente/paciente, a um Psicólogo e, quando houver, ao Agendamento de origem; Histórico consultável em um só lugar | Resolve: PB-03 |
| OBJ-04 | Garantir segurança e Auditoria | Indicador: 100% das ações de gestão e dos acessos a Informação restrita registradas na Auditoria e 0 Senhas em texto puro visíveis a qualquer Perfil | Resolve: PB-04, PB-02 |
| OBJ-05 | Suportar diferentes Áreas de Atuação sem alterar o sistema | Indicador: Nova Área de Atuação com seu Modelo de registro criada só por configuração, sem alteração de código | Resolve: PB-05 |
| OBJ-06 | Entregar requisitos consistentes e rastreáveis, suficientes para outra equipe iniciar a implementação | Indicador: 100% dos RF com ao menos 1 HU, 1 CA e 1 teste conceitual; 0 termos fora do Glossário | Resolve: PB-05 |


### 1.1.4 Posicionamento

Para a Organização que reúne psicólogos de várias Áreas de Atuação e precisa saber quem acessa cada informação, a Plataforma é um sistema unificado de acesso, cadastros, Agenda e Atendimentos. Ao contrário de planilhas e ferramentas isoladas, ela centraliza os dados, restringe o acesso por Perfil, Vínculo e Classificação da informação, registra Auditoria e se adapta a cada Área de Atuação por configuração.

### 1.1.5 Escopo e fronteiras

**Dentro do Escopo**

- M1 Identidade e acesso: Login, Usuários, Perfis, Permissões, Ativação e Bloqueio, proteção de Senhas
- M2 Administração: Painel geral e operações do Administrador sobre Usuários, Psicólogos e Clientes/pacientes; consulta à Auditoria
- M3 Psicólogos: Perfil profissional, Áreas de Atuação (com seus Tipos de atendimento) e Vínculo com Clientes/pacientes
- M4 Clientes/pacientes: Cadastro administrativo, Situação e Vínculo com Psicólogo
- M5 Agenda: Disponibilidade, Agendamento, Confirmação, Cancelamento e Situação
- M6 Atendimento: Registro conceitual do Atendimento (usando o Tipo de atendimento da Área) e Histórico, sem dados reais
- M7 Inovação: Modelos de registro por Área de Atuação, com Classificação por Campo (DEC-01)
  **Delimitação entre módulos** (para não duplicar requisitos):
  - M1 é dono de Usuário, Perfil, Permissão, Ativação e Bloqueio.
  - M3 é dono de Psicólogo, Área de Atuação e Vínculo; M4 apenas exibe o Vínculo no cadastro do Cliente/paciente.
  - M4 é dono do cadastro do Cliente/paciente.
  - M2 é a camada de operação do Administrador (painel, consultas consolidadas e Auditoria) e não recria regras de M1, M3 e M4.
    Cada requisito pertencerá a um único módulo.

---

**Fora do escopo**

- FE-01: Conteúdo clínico real (prontuário, evolução, diagnóstico, testes, laudos)
  Atendimento é conceitual; dados reais são proibidos
- FE-02: Gestão financeira (cobrança, faturamento, convênios)
  Não faz parte do problema enunciado
- FE-03: Gestão documental completa (arquivos, versões, assinatura)
  "Documentos" tratados como Registro de atendimento e Histórico (PR-07)
- FE-04: Atendimento remoto (videochamada, chat)
  Não faz parte do problema enunciado
- FE-05: Integração com agenda externa e canais além do e-mail (SMS, push)
  Extensão futura do Serviço externo
- FE-06: Várias Organizações ou unidades
  PR-01
- FE-07: Validação externa de registro profissional e de identidade
  O registro profissional é informado manualmente
- FE-08: Pessoa jurídica ou grupo como Cliente/paciente
  Apenas pessoa física
- FE-09: Autoatendimento do Cliente/paciente além da consulta (agendar, confirmar, cancelar)
  Evolução futura (DEC-02)
- FE-10: Programar o sistema, infraestrutura, implantação e migração das planilhas atuais
  O entregável é o Dossiê (RE-01)
- FE-11: Disponibilidade recorrente (ex.: "toda segunda, 14h às 18h")
  Cada Disponibilidade é um intervalo único (RF-035); a recorrência é evolução futura

### 1.1.6 Premissas

| ID | Premissa | Se for falsa |
|---|---|---|
| PR-01 | Premissa: A Plataforma atende uma única Organização, sem multiunidade | Se falsa: Surge um eixo "Organização/unidade" de isolamento de dados |
| PR-02 | Premissa: Não há autocadastro: Usuários são criados pelo Administrador (RN-001) e ativados por e-mail | Se falsa: Surge fluxo público de cadastro com verificação de identidade |
| PR-03 | Premissa: Um Psicólogo tem uma ou mais Áreas de Atuação; cada Atendimento é registrado em uma única Área | Se falsa: Muda a origem do Modelo de registro usado em cada Atendimento |
| PR-04 | Premissa: Um Cliente/paciente pode ter Vínculos ativos com mais de um Psicólogo, inclusive de Áreas diferentes | Se falsa: Vínculo deixa de ser N:N |
| PR-05 | Premissa: Um Usuário tem um ou mais Perfis; as Permissões efetivas são a união das dos seus Perfis, sempre limitadas pelo Vínculo quando o dado é Informação restrita | Se falsa: Usuário–Perfil passa a 1:N |
| PR-06 | Premissa: O Responsável legal de menor é dado do cadastro, não Ator nem Usuário distinto; o acesso do menor, se habilitado, é exercido pelo responsável | Se falsa: Surge um novo Ator e regras de representação |
| PR-07 | Premissa: Os "documentos" do enunciado correspondem ao Registro de atendimento e ao Histórico; não há módulo de gestão documental | Se falsa: Novo módulo a modelar (arquivos, versões, assinatura) |
| PR-08 | Premissa: A informação tem dois níveis de Classificação, administrativa e restrita; a de cada dado é fixada nas RN | Se falsa: Mais níveis ampliam a matriz de Permissões |
| PR-09 | Premissa: Acesso por navegador web, em desktop e dispositivos móveis, em português do Brasil | Se falsa: Aplicativo nativo exigiria RNF de offline e push |
| PR-10 | Premissa: A Organização dispõe de serviço de e-mail utilizável pela Plataforma | Se falsa: Ativação e redefinição de Senha precisariam de outro canal |
| PR-11 | Premissa: A Inovação é Modelos de registro por Área de Atuação (DEC-01) até decisão em contrário | Se falsa: Reescrever RF, RN e HU de M7 e os RNF de flexibilidade |
| PR-12 | Premissa: A Organização mantém ao menos 2 Administradores ativos, para que o Bloqueio automático de um deles possa ser revertido por outro (RN-005, RN-009) | Se falsa: O Bloqueio automático do único Administrador ativo deixa a Plataforma sem quem desbloqueie e exigiria um procedimento de contingência fora da Plataforma |


### 1.1.7 Restrições

| ID | Restrição | Origem |
|---|---|---|
| RE-01 | Restrição: O entregável é o Dossiê de Modelagem (modelos integrados e rastreáveis); não há código | Origem: Enunciado |
| RE-02 | Restrição: O Dossiê deve bastar para que outra equipe inicie a implementação | Origem: Enunciado |
| RE-03 | Restrição: Proibido usar dados reais de pacientes; apenas Dados fictícios | Origem: Enunciado |
| RE-04 | Restrição: Senhas nunca visíveis em texto puro, nem ao Administrador | Origem: Enunciado |
| RE-05 | Restrição: As operações do Administrador respeitam segurança e Auditoria | Origem: Enunciado |
| RE-06 | Restrição: Grupo de até 6 alunos; AV3 vale 10,0 pontos; prazo de entrega a confirmar | Origem: Enunciado e lacuna |
| RE-07 | Restrição: Conformidade conceitual com a LGPD (Lei nº 13.709/2018, que trata dado de saúde como dado pessoal sensível) e com o sigilo profissional. O detalhamento normativo fica para a etapa de qualidade e deve ser validado com o professor | Origem: Adotada |
| RE-08 | Restrição: Terminologia única do Glossário, IDs estáveis e independência de linguagem e framework | Origem: Adotada |


## 1.2 Glossário do domínio

### 1.2.1 Plataforma, acesso e segurança

| Termo | Definição |
|---|---|
| Plataforma (sistema) | Produto em modelagem neste Dossiê. Nos RF usa-se "O sistema deve…"; nos demais textos, "Plataforma" |
| Organização | Entidade que reúne os Psicólogos e contrata a Plataforma. Única nessa versão (PR-01) |
| Usuário | Pessoa com conta de acesso (identificador, Senha, Perfis e Situação do Usuário). Um Cliente/paciente pode existir só como cadastro, sem ser Usuário |
| Perfil | Conjunto nomeado de Permissões atribuído a Usuários. Perfis padrão: Administrador, Psicólogo, Atendente e Cliente/paciente. Não confundir com Perfil profissional |
| Situação do Perfil | Estado do Perfil: Ativo ou Inativo. Os Perfis padrão não são excluídos, só inativados quando não houver Usuário ativo neles, e um Perfil inativo não pode ser atribuído a Usuários (RN-008) |
| Permissão | Autorização para realizar uma operação (consultar, criar, alterar, inativar) sobre um tipo de informação |
| Ator | Papel externo que interage com a Plataforma nos modelos. Os quatro Atores humanos correspondem aos Perfis padrão, o Serviço externo é Ator sem Perfil |
| Login | Autenticação por identificador e Senha, que abre uma Sessão (período autenticado, encerrado por logout ou inatividade) |
| Senha | Segredo de autenticação. Guardada só de forma protegida e irreversível, nunca exibida, registrada ou enviada em texto puro, nem ao Administrador |
| Situação do Usuário (Ativação e Bloqueio) | Estado da conta: Pendente de ativação, Ativo ou Bloqueado (RN-002). Não existe "Inativo" para Usuário. |
| Ativação: o Usuário confirma o e-mail e define a Senha. | Bloqueio: suspensão do acesso, manual ou automática, reversível pelo Administrador. Cobre também quem saiu da Organização |
| Auditoria | Trilha não editável de eventos (quem, o quê, quando, sobre qual objeto e com que resultado), consultada pelo Administrador |
| Notificação | Mensagem enviada por e-mail via Serviço externo. Traz só o mínimo necessário e nunca Informação restrita |
| Serviço externo | Sistema de terceiros acionado pela Plataforma. Nessa versão, apenas e-mail. Não é Usuário |


### 1.2.2 Pessoas e relacionamentos

| Termo | Definição |
|---|---|
| Administrador | Ator e Perfil que gerencia Usuários, Perfis, Permissões, Psicólogos e Clientes/pacientes e consulta a Auditoria (o "administrador geral" do enunciado) |
| Psicólogo | Ator e Perfil. Profissional que realiza Atendimentos. Possui Perfil profissional e ao menos uma Área de Atuação |
| Atendente | Ator e Perfil de apoio administrativo: executa cadastros, consultas administrativas e opera a Agenda (agendar, confirmar, cancelar e registrar a Situação do Agendamento), sem acesso a Informação restrita |
| Cliente/paciente | Ator e Perfil (somente consulta). Pessoa física atendida em qualquer Área de Atuação (paciente, aluno, colaborador, periciando, atleta etc.). Seu cadastro administrativo (identificação e contato) é Informação administrativa. Evitar "paciente" ou "cliente" isolados |
| Responsável legal | Pessoa que responde por Cliente/paciente menor de idade. É dado do cadastro, não Ator (PR-06) |
| Perfil profissional | Dados profissionais do Psicólogo: identificação, registro profissional (CRP), descrição, contatos e Áreas de Atuação |
| Área de Atuação | Campo de prática da Psicologia (clínica, organizacional, escolar, hospitalar, social, jurídica, esportiva ou outra), cadastro configurável pelo Administrador, com seus Tipos de atendimento |
| Vínculo | Relação formal entre Psicólogo e Cliente/paciente, com início, fim e Situação. É a condição para o Psicólogo acessar Informação restrita daquele Cliente/paciente |
| Situação do Vínculo | Estado do Vínculo: Ativo ou Encerrado (RN-017). Só pode haver um Vínculo ativo entre o mesmo Psicólogo e o mesmo Cliente/paciente |
| Transferência de Vínculo | Encerramento do Vínculo de um Cliente/paciente com um Psicólogo e criação, na mesma operação, de novo Vínculo com outro Psicólogo, feita pelo Administrador (RN-019) |
| Situação do Cliente/paciente | Estado administrativo do cadastro: Ativo ou Inativo (RN-022). Cliente/paciente inativo não recebe novos Agendamentos |


### 1.2.3 Agenda e atendimento

| Termo | Definição |
|---|---|
| Agenda | Conjunto de Disponibilidades e Agendamentos de um Psicólogo |
| Disponibilidade | Intervalo único de data e hora, sem recorrência (FE-11), em que o Psicólogo aceita Agendamentos |
| Agendamento | Reserva de um intervalo de data e hora (início e fim), contido em uma Disponibilidade de um Psicólogo, para um Cliente/paciente com Vínculo ativo com ele. Fica ligado a esse Vínculo (RN-031) |
| Situação do Agendamento (Confirmação e Cancelamento) | Agendado, Confirmado, Cancelado, Realizado ou Faltou (Agendado é o valor inicial; Cancelado, Realizado e Faltou são finais, RN-028). Confirmação registra que a presença está confirmada. Cancelamento encerra o Agendamento antes da realização, com registro do motivo, de quem cancelou e quando, e é automático quando o Vínculo é encerrado ou transferido (RN-050). Realizado é atribuído ao registrar o Atendimento a partir do Agendamento (RN-037) ou manualmente (RF-042). Faltou registra que o Cliente/paciente não compareceu |
| Atendimento | Encontro realizado entre Psicólogo e Cliente/paciente com Vínculo ativo. Pode ou não ter Agendamento de origem. Evitar "consulta" e "sessão" |
| Tipo de atendimento | Classificação do Atendimento definida no cadastro da Área de Atuação (exemplo: primeiro atendimento, retorno) |
| Registro de atendimento | Descrição conceitual de um Atendimento, preenchida pelo Psicólogo, sem conteúdo clínico real. Seu conteúdo é Informação restrita, exceto Campos classificados como administrativos |
| Histórico | Sequência cronológica dos Atendimentos de um Cliente/paciente |


### 1.2.4 Classificação da informação e flexibilidade

| Termo | Definição |
|---|---|
| Classificação da informação | Nível de sigilo de um dado: administrativa ou restrita (PR-08). A de cada dado é fixada nas RN; a de cada Campo é definida no Modelo de registro e, se não for definida, vale restrita (RN-044) |
| Informação administrativa | Dado de identificação, contato e organização do serviço (cadastros, Agenda e, do Atendimento, data, Situação, Psicólogo e Tipo de atendimento). Não revela o conteúdo do Atendimento |
| Informação restrita | Dado sigiloso, em especial o conteúdo do Registro de atendimento (exceto Campos administrativos). Exige Permissão e Vínculo ativo, não é lida pelo Administrador nem pelo Atendente, e cada acesso é registrado na Auditoria (DEC-03, RN-018, RN-038) |
| Informação disponibilizada | Parte da Informação restrita de um Atendimento que o Psicólogo decide tornar consultável pelo Cliente/paciente (RN-041) |
| Modelo de registro | Estrutura de Campos definida pelo Administrador para uma Área de Atuação e usada no Registro de atendimento |
| Campo | Item de um Modelo de registro, com nome, tipo, obrigatoriedade e Classificação da informação. Os tipos são os registrados na Plataforma, inicialmente texto curto, texto longo, número, data, lista de opções e sim/não (RN-045) |
| Versão do Modelo | Estado do Modelo de registro em um momento. Toda alteração dos Campos, inclusive a retirada de um Campo, gera uma nova Versão (RF-056, RF-057); todo Registro de atendimento preserva a versão com que foi criado |


### 1.2.5 Termos do método

| Termo | Definição |
|---|---|
| Requisito funcional (RF) | Comportamento que o sistema deve realizar, escrito como "O sistema deve…" |
| Requisito não funcional (RNF) | Qualidade ou restrição do sistema, com critério mensurável |
| Regra de negócio (RN) | Política ou restrição do domínio, independente de tecnologia, que o sistema deve respeitar |
| História de usuário (HU) | "Como [Ator], quero [ação], para [benefício]", ligada a um RF |
| Caso de uso (UC) | Funcionalidade que um Ator realiza na Plataforma para atingir um objetivo, nomeada como verbo + objeto e ligada a um ou mais RF |
| Critério de aceite (CA) | Condição verificável no formato Dado/Quando/Então |
| Teste conceitual | Descrição de verificação (passos e resultado esperado), sem automação, derivada de um CA |
| Rastreabilidade | Ligação entre requisito, caso de uso, classe, interação, persistência, qualidade e teste |
| Dados fictícios | Dados inventados usados em exemplos e testes. Dados reais de pacientes são proibidos |
| Dossiê | Conjunto integrado e rastreável de requisitos e modelos da Plataforma, sem código, suficiente para outra equipe iniciar a implementação (RE-01, RE-02) |


## 1.3 Mapa de stakeholders e atores

### 1.3.1 Stakeholders

Interesses principais - Influência - Ator do sistema?

Influência = Capacidade de alterar o escopo ou vetar decisões

- STK-01
- Direção da Organização (patrocinadora)
- Contratar a construção com segurança, reduzir risco jurídico e retrabalho, ter visão consolidada
- Influência: Alta
- Não: aprova escopo e investimento



- STK-02
- Administrador geral
- Gerir Usuários, Perfis e Permissões com controle e Auditoria, sem expor Senhas
- Influência: Alta
- Sim: ACT-01



- STK-03
- Psicólogos de todas as Áreas de Atuação (inclui coordenadores de área como fonte de requisitos)
- Agenda e Histórico simples, sigilo, autonomia, Modelos adequados à sua área
- Influência: Alta
- Sim: ACT-02



- STK-04
- Atendentes (apoio administrativo)
- Cadastros e consultas ágeis; clareza sobre o que podem ver
- Influência: Média
- Sim: ACT-03



- STK-05
- Clientes/pacientes
- Privacidade e transparência sobre seus dados e Agendamentos
- Influência: Média
- Sim: ACT-04



- STK-06
- Responsáveis legais de menores
- Representar o menor e acompanhar seus Agendamentos
- Influência: Baixa
- Não: agem por meio do ACT-04 (PR-06)



- STK-07
- TI da Organização
- Arquitetura sustentável, segurança, integração com e-mail, manutenibilidade
- Influência: Alta
- Não: influencia por requisitos não funcionais e restrições



- STK-08
- Jurídico e Encarregado de dados (LGPD)
- Conformidade com a LGPD e o sigilo profissional. Trilha de Auditoria confiável
- Influência: Alta
- Não: influencia por requisitos de conformidade e Auditoria



- STK-09
- Órgãos reguladores e conselho profissional (exemplo: ANPD, CRP/CFP)
- Cumprimento das normas de proteção de dados, ética e guarda de registros
- Influência: Alta (normativa)
- Não: define normas que a Plataforma deve cumprir



- STK-10
- Provedor do Serviço externo (e-mail)
- Uso dentro dos limites e do contrato do serviço
- Influência: Baixa
- Sim: o serviço é o ACT-05



- STK-11
- Equipe de implementação futura
- Dossiê claro, completo e rastreável para iniciar o desenvolvimento
- Influência: Média
- Não: lê o Dossiê

### 1.3.2 Atores

ID - Stakeholder - Tipo - Objetivos e responsabilidades - Limites de acesso

- ACT-01
- Administrador
- STK-02
- Primário (obrigatório)
- Gerenciar Usuários, Perfis, Permissões, Psicólogos e Clientes/pacientes; consultar a Auditoria; configurar Áreas de Atuação e Modelos de registro; executar operações autorizadas
- Nunca vê Senhas em texto puro, não acessa Informação restrita (DEC-03) e suas ações são auditadas



- ACT-02
- Psicólogo
- STK-03
- Primário (obrigatório)
- Gerenciar o próprio Perfil profissional e Agenda; acessar Clientes/pacientes vinculados; registrar Atendimentos e preencher o Modelo de registro da Área de Atuação
- Informação restrita só de Clientes/pacientes com Vínculo ativo



- ACT-03
- Atendente
- STK-04
- Primário (opcional, incluído)
- Fazer cadastros e consultas administrativas; operar a Agenda (agendar, confirmar, cancelar)
- Sem acesso a Informação restrita



- ACT-04
- Cliente/paciente
- STK-05 (e STK-06, se menor)
- Primário (opcional, incluído)
- Consultar Informação disponibilizada: dados cadastrais próprios, Agendamentos e Histórico (datas e Situações); gerenciar a própria Senha
- Somente consulta e somente o que é seu, exceto a própria Senha



- ACT-05
- Serviço externo
- STK-10
- Secundário, de apoio (opcional, incluído: e-mail)
- Entregar e-mails de Ativação, redefinição de Senha e Notificações de Agenda
- Não é Usuário, recebe só conteúdo mínimo

### 1.3.3 Matriz ator × módulo

G = gerencia; C = consulta; * = com restrição (só o próprio, só vinculados e/ou só Informação administrativa); S = o sistema aciona o Serviço externo (e-mails de Ativação e redefinição de Senha em M1; Notificações de Agenda em M5); — = sem interação

| Módulo | Administrador | Psicólogo | Atendente | Cliente/paciente | Serviço externo |
|---|---|---|---|---|---|
| M1 Identidade e acesso | G | G* (própria Senha) | G* (própria Senha) | G* (própria Senha) | S |
| M2 Administração | G | — | — | — | — |
| M3 Psicólogos | G | G* (próprio Perfil profissional) | C | C* (seu Psicólogo) | — |
| M4 Clientes/pacientes | G | C* (vinculados) | G* (cadastro administrativo) | C* (próprios dados) | — |
| M5 Agenda | C | G* (própria Agenda) | G | C* | S |
| M6 Atendimento | C* (dados administrativos) | G* (vinculados) | C* (dados administrativos) | C* (Informação disponibilizada) | — |
| M7 Inovação | G | G* (preenche) | C* (Campos administrativos) | — | — |


## 1.4 Diagrama de contexto

> **[Inserir figura: Diagrama de Contexto (Plataforma de Psicologia), arquivo .drawio.png do Trello]**

Diagrama de contexto: a Plataforma como caixa central e os atores/sistemas externos ao redor (ACT-01 a ACT-05). Arquivo editável: Diagrama\_de\_Contexto\_Plataforma\_de_Psicologia.drawio.png (feito no draw.io).

**Fluxos do diagrama**

| Ator | Entrada (ator → plataforma) | Saída (plataforma → ator) |
| --- | --- | --- |
| Administrador (ACT-01) | Dados de Gestão | Painel e Auditoria |
| Psicólogo (ACT-02) | Agenda e Atendimentos | Histórico e Registros |
| Atendente (ACT-03) | Cadastro e Agendamentos | Listas Administrativas |
| Cliente/paciente (ACT-04) | Credenciais | Dados e Histórico próprios |
| Serviço externo – e-mail (ACT-05) | Resultado do envio | Emails |

**Notas**

- O Administrador e o Atendente nunca recebem Informação restrita (DEC-03).
- A Senha nunca sai da plataforma em texto puro (RE-04).
- Os itens fora do escopo (FE-01 a FE-10) não aparecem no diagrama.
- Detalhes de cada fluxo ficam nos casos de uso, nos diagramas de atividades e nos de sequência.

## 1.5 Decisões do grupo

### 1.5.1 Decisões DEC-01 a DEC-08

**Inovação (DEC-01):** Modelos de registro por Área de Atuação. O Administrador define campos extras do registro de atendimento para cada área (psicologia clínica, escolar etc.), com tipo, obrigatoriedade e classificação (administrativo ou restrito). É o que prova a "flexibilidade" e a "segurança" da questão central.

**Atores (DEC-02):** 5 atores.

- Administrador
- Psicólogo
- Atendente (incluído)
- Cliente/paciente (incluído, só consulta)
- Serviço externo (apenas e-mail)

**Controle de acesso (DEC-03):** três eixos combinados: Perfil (o que a pessoa faz), Vínculo (sobre quem) e Classificação da informação (qual dado). O Administrador gerencia o acesso, mas **não lê** informação restrita.

**Agendamento ligado ao Vínculo (DEC-04):** o Agendamento guarda `vinculo_id` e continua com `psicologo_id` e `cliente_id`, com uma FK composta para o Vínculo que garante que coincidam. O mesmo vale para a Disponibilidade, com FK composta `(disponibilidade_id, psicologo_id)`. Fica rastreável e os UNIQUE continuam valendo. O custo é a repetição de dados, que a FK mantém consistente. Vínculo ativo e Cliente/paciente ativo (RN-031) são validados pela aplicação. Pendente: decidir se o Atendimento segue o mesmo padrão.

**Convenção das HU (DEC-05):** "Usuário de qualquer Perfil" nas HU significa ACT-01 a ACT-04 e não é um Ator novo. Nas HU de RF acionado pelo sistema, o Ator é quem se beneficia.

**Último Administrador (DEC-06):** a RN-009 vale para o Bloqueio manual e para remover ou inativar o Perfil Administrador do último Administrador ativo. O Bloqueio automático (RF-008) vale para todas as contas e é tratado pela premissa PR-12 (a Organização mantém ao menos 2 Administradores ativos).

**Eventos da Auditoria (DEC-07):** a RN-053 lista os eventos obrigatórios da Auditoria (Login, Bloqueio e desbloqueio, criação e alteração de cadastros e de acesso, e acesso a Informação restrita), para tornar verificável o "100%" do OBJ-04.

**Cancelamento automático (DEC-08):** ao encerrar ou transferir um Vínculo, os Agendamentos futuros dele em "Agendado" ou "Confirmado" são cancelados automaticamente na mesma operação (RN-050), com confirmação do professor. O M3 avisa o M5 por interface, para não criar ciclo de dependência entre os dois módulos.


> **Atualização de status (integração).** A DEC-04 (se o Atendimento guarda o Vínculo) foi decidida pela Função 2: o Atendimento **não** guarda `vinculo_id`; o Vínculo se deduz pelo par Psicólogo/Cliente e pela data (ver Parte 3). Nenhuma outra decisão mudou.

### 1.5.2 Módulo de inovação

**Modelos de registro por Área de Atuação (**`DEC-01` **):** Modelos de registro configuráveis por Área de Atuação. O Administrador define Campos adicionais do Registro de atendimento (tipo, obrigatoriedade e Classificação da informação); o Psicólogo preenche; o Atendente vê só Campos administrativos.

# Parte 2 — Requisitos, regras, histórias e casos de uso (Função 1)

**Objetivo.** Delimitar o problema, o escopo e a linguagem do domínio antes da modelagem: quem usa a Plataforma, o que ela resolve e o que fica de fora.

**Como ler.** O Documento de Visão (1.1) conta o contexto e o escopo; o Glossário (1.2) fixa os termos que todo o dossiê usa; o Mapa de stakeholders e atores (1.3) diz quem interage com a Plataforma; o Diagrama de contexto (1.4) mostra a Plataforma e seu entorno; as decisões (1.5) registram as escolhas que moldam os modelos.

**Relação com o sistema.** É a base de tudo: os 5 atores definidos aqui aparecem nos casos de uso, e as decisões DEC-01 (modelos de registro por Área) e DEC-03 (acesso por Perfil, Vínculo e Classificação) orientam as Partes 3 a 5.

## 2.1 Requisitos funcionais (RF)

Módulo 1 (Identidade e Acesso)

- **RF-001:** O sistema deve autenticar o Usuário por identificador e Senha, abrindo uma Sessão.
- **RF-002:** O sistema deve encerrar a Sessão por logout ou por inatividade.
- **RF-003:** O sistema deve permitir ao Administrador criar um Usuário, inicialmente "Pendente de ativação".
- **RF-004:** O sistema deve enviar e-mail de Ativação via Serviço externo e permitir que o Usuário defina sua Senha ao ativar a conta.
- **RF-005:** O sistema deve permitir a redefinição de Senha por e-mail.
- **RF-006:** O sistema deve permitir que o Usuário altere a própria Senha.
- **RF-007:** O sistema deve permitir que o Administrador bloqueie e desbloqueie um Usuário.
- **RF-008:** O sistema deve bloquear a conta automaticamente após falhas consecutivas de Login (quantidade em RN-005).
- **RF-009:** O sistema deve permitir criar, alterar e inativar Perfis.
- **RF-010:** O sistema deve permitir atribuir e remover Perfis de um Usuário.
- **RF-011:** O sistema deve permitir definir as Permissões de cada Perfil.
- **RF-012:** O sistema deve verificar Permissão (e Vínculo, para Informação restrita) em cada operação.

Módulo 2 (Administração)

- **RF-013:** O sistema deve exibir ao Administrador um painel geral com totais de Usuários por Situação, Psicólogos ativos, Clientes/pacientes por Situação e Agendamentos do dia.
- **RF-014:** O sistema deve permitir ao Administrador listar e pesquisar, de forma consolidada, Usuários, Psicólogos e Clientes/pacientes, com filtros por Situação, Perfil e Área de Atuação.
- **RF-015:** O sistema deve permitir ao Administrador acessar, a partir do painel e das listas, as operações de gestão definidas em M1, M3 e M4.
- **RF-016:** O sistema deve permitir ao Administrador consultar a Auditoria, filtrando por Usuário, ação, objeto, período e resultado.
- **RF-017:** O sistema deve exibir cada evento da Auditoria com quem, o quê, quando, sobre qual objeto e com que resultado.

Módulo 3 (Psicólogos)

- **RF-018:** O sistema deve permitir ao Administrador cadastrar um Psicólogo, ligado a um Usuário com Perfil Psicólogo, com nome, registro profissional, contatos e ao menos uma Área de Atuação.
- **RF-019:** O sistema deve permitir ao Administrador alterar e inativar um Psicólogo.
- **RF-020:** O sistema deve permitir ao Psicólogo alterar os dados do próprio Perfil profissional que a RN-014 define como editáveis.
- **RF-021:** O sistema deve exibir o Perfil profissional do Psicólogo (nome e Áreas de Atuação) ao Administrador, ao Atendente e ao Cliente/paciente vinculado.
- **RF-022:** O sistema deve permitir ao Administrador criar, alterar e inativar Áreas de Atuação com seus Tipos de atendimento, recusando a inativação da única Área ativa de um Psicólogo ativo.
- **RF-023:** O sistema deve permitir ao Administrador associar e desassociar um Psicólogo de Áreas de Atuação, mantendo ao menos uma Área ativa por Psicólogo ativo (RN-015).
- **RF-024:** O sistema deve permitir criar um Vínculo entre Psicólogo e Cliente/paciente, com data de início.
- **RF-025:** O sistema deve permitir encerrar um Vínculo (data de fim e motivo) e transferir o Cliente/paciente para outro Psicólogo.
- **RF-026:** O sistema deve exibir ao Psicólogo seus Clientes/pacientes vinculados, com nome e contato (Informação administrativa).

Módulo 4: (Clientes/pacientes)

- **RF-027:** O sistema deve permitir ao Administrador e ao Atendente cadastrar um Cliente/paciente com identificação e contato (dados fictícios).
- **RF-028:** O sistema deve permitir ao Administrador e ao Atendente alterar os dados cadastrais de um Cliente/paciente.
- **RF-029:** O sistema deve permitir ao Administrador e ao Atendente inativar e reativar um Cliente/paciente.
- **RF-030:** O sistema deve permitir registrar o Responsável legal no cadastro de Cliente/paciente menor de idade.
- **RF-031:** O sistema deve permitir pesquisar e listar Clientes/pacientes: todos, para o Administrador e o Atendente; apenas os vinculados, para o Psicólogo.
- **RF-032:** O sistema deve exibir, no cadastro do Cliente/paciente, os Vínculos existentes (somente exibição; a gestão é do M3).
- **RF-033:** O sistema deve permitir associar o Usuário com Perfil Cliente/paciente ao seu cadastro.
- **RF-034:** O sistema deve permitir ao Cliente/paciente consultar seus próprios dados cadastrais.

Módulo 5: (Agenda)

- **RF-035:** O sistema deve permitir ao Psicólogo definir sua Disponibilidade (intervalo de data e hora).
- **RF-036:** O sistema deve permitir ao Psicólogo alterar e remover uma Disponibilidade sem Agendamento ativo.
- **RF-037:** O sistema deve exibir a Agenda do Psicólogo (Disponibilidades e Agendamentos).
- **RF-038:** O sistema deve permitir ao Psicólogo e ao Atendente criar um Agendamento de um Cliente/paciente, informando início e fim dentro de uma Disponibilidade do Psicólogo.
- **RF-039:** O sistema deve impedir Agendamento que gere conflito de horário para o Psicólogo ou para o Cliente/paciente.
- **RF-040:** O sistema deve permitir confirmar um Agendamento.
- **RF-041:** O sistema deve permitir cancelar um Agendamento, registrando o motivo, quem cancelou e quando.
- **RF-042:** O sistema deve permitir registrar o Agendamento como Realizado ou Faltou.
- **RF-043:** O sistema deve enviar Notificação por e-mail, pelo Serviço externo, ao Cliente/paciente ao criar e ao cancelar um Agendamento.
- **RF-044:** O sistema deve permitir ao Cliente/paciente consultar seus Agendamentos.
- **RF-045:** O sistema deve permitir ao Administrador consultar as Agendas dos Psicólogos.

Módulo 6: (Atendimento)

- **RF-046:** O sistema deve permitir ao Psicólogo registrar um Atendimento de Cliente/paciente vinculado, informando Área de Atuação, Tipo de atendimento e data e hora, a partir de um Agendamento ou avulso.
- **RF-047:** O sistema deve permitir ao Psicólogo preencher o Registro de atendimento conforme o Modelo de registro vigente da Área de Atuação (M7).
- **RF-048:** O sistema deve permitir ao Psicólogo alterar o Registro de atendimento que ele preencheu, mantendo a Versão do Modelo original.
- **RF-049:** O sistema deve permitir ao Psicólogo consultar o Histórico de um Cliente/paciente vinculado.
- **RF-050:** O sistema deve exibir ao Administrador e ao Atendente apenas os dados administrativos dos Atendimentos (data, Situação, Psicólogo e Tipo de atendimento).
- **RF-051:** O sistema deve permitir ao Psicólogo disponibilizar ao Cliente/paciente parte da Informação restrita de um Atendimento.
- **RF-052:** O sistema deve permitir ao Cliente/paciente consultar seu Histórico (datas e Situações) e a Informação disponibilizada.
- **RF-053:** O sistema deve registrar na Auditoria cada acesso a Informação restrita.

Módulo 7: (Inovação)

- **RF-054:** O sistema deve permitir ao Administrador criar um Modelo de registro para uma Área de Atuação.
- **RF-055:** O sistema deve permitir ao Administrador definir os Campos de um Modelo, com nome, tipo, obrigatoriedade e Classificação da informação.
- **RF-056:** O sistema deve gerar uma nova Versão do Modelo sempre que o Administrador alterar seus Campos.
- **RF-057:** O sistema deve permitir ao Administrador inativar um Modelo de registro sem alterar os Registros de atendimento já criados. A retirada de um Campo gera uma nova Versão do Modelo (RF-056).
- **RF-058:** O sistema deve apresentar ao Psicólogo, ao preencher o Registro de atendimento, o formulário da Versão vigente do Modelo da Área de Atuação.
- **RF-059:** O sistema deve validar cada valor informado conforme o tipo e a obrigatoriedade do Campo.
- **RF-060:** O sistema deve exibir ao Atendente apenas os valores de Campos classificados como administrativos.

## 2.2 Requisitos não funcionais (RNF)

Módulo 1 (Identidade e Acesso)

- **RNF-001** (QC-02): A Senha deve ser guardada apenas com hash irreversível e salt; nunca exibida, registrada ou enviada em texto puro, nem ao Administrador.
- **RNF-002** (QC-02): Toda comunicação entre navegador e sistema deve usar canal criptografado (TLS).
- **RNF-003** (QC-02): A Sessão deve expirar após 30 minutos de inatividade.
- **RNF-004** (QC-04): Toda verificação de Permissão deve passar por um único serviço de autorização, sem regras de acesso duplicadas nos outros módulos.
- **RNF-020** (QC-06, QC-07): O Bloqueio manual de um Usuário deve pedir confirmação explícita antes de executar, identificando o Usuário que será bloqueado.

Módulo 2 (Administração)

- **RNF-005** (QC-09): O painel geral deve carregar em até 3 segundos com até 10.000 cadastros.
- **RNF-006** (QC-09): A consulta à Auditoria filtrada por período deve responder em até 3 segundos.

Módulo 3 (Psicólogos)

- **RNF-007** (QC-06, QC-07): Ações difíceis de desfazer (inativar Psicólogo, encerrar ou transferir Vínculo) devem pedir confirmação explícita antes de executar; a confirmação de encerrar ou transferir Vínculo informa quantos Agendamentos futuros serão cancelados (RN-050).
- **RNF-008** (QC-05): Criar uma nova Área de Atuação com seus Tipos de atendimento deve ser possível só por configuração, sem alteração de código.

Módulo 4: (Clientes/pacientes)

- **RNF-009** (QC-06): Os formulários de cadastro devem validar campos obrigatórios e formatos antes de gravar e indicar a mensagem de erro no campo correspondente.
- **RNF-010** (QC-02): Os dados pessoais do Cliente/paciente devem ser tratados como dados sensíveis (LGPD, RE-07), coletando apenas o necessário ao cadastro.

Módulo 5: (Agenda)

- **RNF-011** (QC-09): A Agenda do dia deve carregar em até 2 segundos †.
- **RNF-012** (QC-03): A criação de Agendamento deve ser atômica: duas solicitações simultâneas para o mesmo horário resultam em apenas um Agendamento.
- **RNF-013** (QC-03, QC-08): A falha no envio de e-mail não deve impedir o Agendamento; o sistema tenta reenviar até 3 vezes † e registra o resultado.
- **RNF-014** (QC-06): A interface deve funcionar em desktop e dispositivos móveis, em português do Brasil (PR-09).
- **RNF-021** (QC-06, QC-07): O Cancelamento manual de um Agendamento deve pedir confirmação explícita antes de executar.

Módulo 6: (Atendimento)

- **RNF-015** (QC-09): A consulta ao Histórico e ao Registro de atendimento deve responder em até 2 segundos.
- **RNF-016** (QC-02, QC-03): Se o acesso a Informação restrita não puder ser registrado na Auditoria, o sistema deve negar o acesso.

Módulo 7: (Inovação)

- **RNF-017** (QC-05): Criar uma nova Área de Atuação com seu Modelo de registro deve ser possível só por configuração, sem alterar código nem a estrutura do banco de dados.
- **RNF-018** (QC-04, QC-05): Incluir um novo tipo de Campo deve exigir apenas uma nova classe de validação e o registro do novo tipo, sem modificar as classes de validação existentes nem o fluxo de preenchimento do Registro.
- **RNF-019** (QC-09): Um Modelo com até 50 Campos deve abrir para preenchimento em até 2 segundos.

## 2.3 Regras de negócio (RN)

Módulo 1 (Identidade e Acesso)

- **RN-001**: Somente o Administrador cria Usuários, de qualquer Perfil (inclui Psicólogo, Atendente e Cliente/paciente). Não há autocadastro (PR-02). A Permissão de criar Usuário pertence exclusivamente ao Perfil Administrador e não pode ser concedida a outro Perfil (RF-011).
- **RN-002:** A Situação do Usuário é "Pendente de ativação", "Ativo" ou "Bloqueado". Pendente passa a Ativo pela Ativação; Ativo passa a Bloqueado e vice-versa por Bloqueio e desbloqueio; Bloqueado não volta a Pendente. Não existe a Situação "Inativo" para Usuário.
- **RN-003:** O link de Ativação é de uso único e vale por 48 horas; depois disso o Administrador reenvia.
- **RN-004:** A Senha tem no mínimo 8 caracteres, com letras e números.
- **RN-005:** A conta é bloqueada após 5 tentativas consecutivas de Login com Senha incorreta; só o Administrador a desbloqueia.
- **RN-006:** As Permissões efetivas de um Usuário são a união das Permissões de seus Perfis (PR-05). Acesso a Informação restrita exige também Vínculo ativo.
- **RN-007:** O Administrador nunca vê nem define a Senha de outro Usuário; a redefinição é feita pelo próprio Usuário, por e-mail.
- **RN-008:** A Situação do Perfil é "Ativo" ou "Inativo". Um Perfil só pode ser inativado quando não houver Usuário ativo nele, e Perfil inativo não pode ser atribuído a Usuários. Isso vale inclusive para os quatro Perfis padrão (Administrador, Psicólogo, Atendente, Cliente/paciente). Perfis não são excluídos, apenas inativados.
- **RN-009:** No Bloqueio manual (RF-007), o Administrador não pode bloquear a própria conta. O Perfil Administrador não pode ser removido do último Administrador ativo (RF-010); a inativação do Perfil já é impedida pela RN-008 enquanto houver Usuário ativo nele. O Bloqueio automático (RF-008, RN-005) vale para qualquer conta e é tratado pela PR-12.

Módulo 2 (Administração)

- **RN-010:** Nenhum Perfil edita ou exclui eventos da Auditoria.
- **RN-011:** Todo evento da Auditoria registra quem, o quê, quando, sobre qual objeto e com que resultado.
- **RN-012:** A própria consulta à Auditoria é registrada na Auditoria.
- **RN-013:** O painel e as listas do Administrador exibem apenas Informação administrativa, nunca Informação restrita nem Senhas (DEC-03).
- **RN-053:** A Auditoria registra obrigatoriamente: (a) Login com sucesso e com falha; (b) Bloqueio e desbloqueio de Usuário, manual ou automático; (c) criação e alteração de Usuário, Perfil, Permissão, Psicólogo, Cliente/paciente, Vínculo, Área de Atuação e Modelo de registro; (d) acesso a Informação restrita, inclusive o negado (RF-053). Também são registrados os eventos da RN-012 e da RN-042.

Módulo 3 (Psicólogos)

- **RN-014:** O Psicólogo edita apenas descrição e contatos do próprio Perfil profissional; nome e registro profissional só o Administrador altera.
- **RN-015:** Um Psicólogo ativo tem pelo menos uma Área de Atuação ativa.
- **RN-016:** O registro profissional é único por Psicólogo.
- **RN-017:** A Situação do Vínculo é "Ativo" ou "Encerrado". Não pode haver dois Vínculos ativos entre o mesmo Psicólogo e o mesmo Cliente/paciente.
- **RN-018:** O Vínculo ativo é condição para o Psicólogo acessar Informação restrita do Cliente/paciente.
- **RN-019**: Somente o Administrador cria, encerra e transfere Vínculos. A transferência encerra o Vínculo anterior e cria o novo na mesma operação. Os Agendamentos futuros do Vínculo encerrado são tratados pela RN-050.
- **RN-020:** Um Psicólogo com Vínculos ativos só pode ser inativado depois de encerrar ou transferir todos eles.
- **RN-021:** Uma Área de Atuação inativa não recebe novos Atendimentos, mas os existentes são preservados.
- **RN-050:** Ao encerrar ou transferir um Vínculo, os Agendamentos futuros dele em "Agendado" ou "Confirmado" são cancelados automaticamente na mesma operação, com autor igual a quem encerrou ou transferiu o Vínculo e com o motivo "Vínculo encerrado" ou "Vínculo transferido", e o Cliente/paciente é notificado (RF-043). Agendamentos "Realizado" e "Faltou" são preservados, e os cancelados não são repassados ao novo Psicólogo. Falha no envio da Notificação não desfaz a operação (RNF-013).

Módulo 4: (Clientes/pacientes)

- **RN-022:** A Situação do Cliente/paciente é "Ativo" ou "Inativo". Cliente/paciente inativo não recebe novos Agendamentos.
- **RN-023:** Cliente/paciente menor de 18 anos exige Responsável legal no cadastro (PR-06).
- **RN-024:** O cadastro contém apenas Informação administrativa (identificação e contato); nada clínico (FE-01).
- **RN-025:** O Cliente/paciente consulta apenas o que é seu e o que lhe foi disponibilizado.
- **RN-026:** O Cliente/paciente não é excluído, apenas inativado; o documento de identificação (fictício) é único.
- **RN-027:** O Psicólogo vê apenas os cadastros de Clientes/pacientes com Vínculo ativo; Administrador e Atendente veem todos os cadastros administrativos.

Módulo 5: (Agenda)

- **RN-028:** A Situação do Agendamento é "Agendado", "Confirmado", "Cancelado", "Realizado" ou "Faltou". Agendado pode ir para Confirmado, Cancelado, Realizado ou Faltou; Confirmado, para Cancelado, Realizado ou Faltou. Cancelado, Realizado e Faltou são finais.
- **RN-029:** Todo Agendamento deve estar contido integralmente em uma Disponibilidade do mesmo Psicólogo. Uma Disponibilidade pode conter vários Agendamentos não cancelados, desde que sem sobreposição (RN-030).
- **RN-030:** Dois Agendamentos não cancelados do mesmo Psicólogo, ou do mesmo Cliente/paciente, não podem ter intervalos sobrepostos. Há sobreposição quando o início de cada um é anterior ao fim do outro; intervalos que apenas se tocam (fim de um igual ao início do outro) não se sobrepõem.
- **RN-031**: O Agendamento exige Vínculo ativo entre Psicólogo e Cliente/paciente, fica ligado a esse Vínculo e exige Cliente/paciente ativo. O Vínculo e a Situação do Cliente/paciente são verificados no momento do Agendamento.
- **RN-032:** O Cancelamento só ocorre antes da realização e registra o motivo, quem cancelou e quando.
- **RN-033**: O Atendente pode agendar, confirmar, cancelar e registrar a Situação (Realizado ou Faltou) de um Agendamento; o Psicólogo gerencia apenas a própria Agenda.
- **RN-034:** Uma Disponibilidade com Agendamento não cancelado só pode ser removida depois do cancelamento. A remoção é lógica: o histórico de Agendamentos cancelados ou realizados é preservado.
- **RN-035:** A Notificação traz apenas data, hora e nome do Psicólogo, nunca Informação restrita nem o motivo do Cancelamento.

Módulo 6: (Atendimento)

- **RN-036:** Todo Atendimento pertence a um Cliente/paciente, um Psicólogo e uma única Área de Atuação (PR-03), e exige Vínculo ativo.
- **RN-037:** O Atendimento criado a partir de um Agendamento muda a Situação dele para "Realizado", pela mesma transição do RF-042. O Agendamento também pode ser marcado como "Realizado" manualmente (RF-042); nesse caso, não gera Atendimento.
- **RN-038:** O conteúdo do Registro de atendimento é Informação restrita, exceto os Campos classificados como administrativos.
- **RN-039:** Somente o Psicólogo do Atendimento preenche e altera o Registro de atendimento.
- **RN-040**: Após a transferência de Vínculo, o novo Psicólogo com Vínculo ativo acessa o Histórico do Cliente/paciente; o anterior perde o acesso.
- **RN-041:** Informação restrita só chega ao Cliente/paciente por decisão do Psicólogo (Informação disponibilizada).
- **RN-042:** Registros de atendimento não são excluídos; toda alteração é auditada. O prazo de guarda deve ser validado (RE-07).
- **RN-043:** Todos os dados de Atendimento usados em exemplos e testes são fictícios (RE-03).
- **RN-051:** Um Atendimento exige Cliente/paciente ativo, com ou sem Agendamento de origem. Quando houver Agendamento de origem, ele deve estar "Agendado" ou "Confirmado", pertencer ao mesmo Psicólogo e ao mesmo Cliente/paciente e originar no máximo um Atendimento.
- **RN-052:** Todo Atendimento tem um Tipo de atendimento ativo, pertencente à Área de Atuação em que é registrado. Uma Área de Atuação ativa tem ao menos um Tipo de atendimento ativo. Tipo inativo não é usado em novos Atendimentos; os existentes são preservados.

Módulo 7: (Inovação)

- **RN-044:** Todo Campo tem Classificação da informação (administrativa ou restrita); se não for definida, vale "restrita".
- **RN-045:** Os tipos de Campo permitidos são os registrados na Plataforma, inicialmente: texto curto, texto longo, número, data, lista de opções e sim/não.
- **RN-046:** Todo Registro de atendimento preserva a Versão do Modelo com que foi criado; alterar o Modelo não muda Registros antigos.
- **RN-047:** Cada Área de Atuação tem no máximo um Modelo vigente.
- **RN-048:** O tipo de um Campo em uso não pode ser alterado; cria-se um novo Campo.
- **RN-049:** Um Campo obrigatório sem valor impede salvar o Registro de atendimento.

## 2.4 Casos de uso

> **[Inserir figura: Diagrama de casos de uso (visão geral), arquivo .drawio.png do Trello]**

Lista de casos de uso no formato verbo + objeto, com os termos do glossário. Base para o diagrama de casos de uso e para as especificações textuais. Rascunho para o grupo revisar.

| ID | Caso de uso | Atores | RF |
| --- | --- | --- | --- |
| **M1** | | | |
| UC-01 | Autenticar Usuário | Administrador, Psicólogo, Atendente, Cliente/paciente | 001, 008 |
| UC-02 | Encerrar Sessão | os mesmos | 002 |
| UC-03 | Ativar conta | Usuário pendente (por e-mail) | 004 |
| UC-04 | Redefinir Senha | Administrador, Psicólogo, Atendente, Cliente/paciente | 005 |
| UC-05 | Alterar própria Senha | os mesmos | 006 |
| UC-06 | Gerenciar Usuários | Administrador | 003, 007 |
| UC-07 | Gerenciar Perfis e Permissões | Administrador | 009, 010, 011 |
| **M2** | | | |
| UC-08 | Consultar painel geral | Administrador | 013, 014, 015 |
| UC-09 | Consultar Auditoria | Administrador | 016, 017 |
| **M3** | | | |
| UC-10 | Gerenciar Psicólogos | Administrador | 018, 019 |
| UC-11 | Editar Perfil profissional | Psicólogo | 020 |
| UC-12 | Consultar Perfil profissional | Administrador, Atendente, Cliente/paciente | 021 |
| UC-13 | Gerenciar Áreas de Atuação | Administrador | 022, 023 |
| UC-14 | Gerenciar Vínculos | Administrador | 024, 025 |
| UC-15 | Consultar Clientes/pacientes vinculados | Psicólogo | 026 |
| **M4** | | | |
| UC-16 | Gerenciar Cliente/paciente | Administrador, Atendente | 027 a 030, 033 |
| UC-17 | Consultar cadastro de Cliente/paciente | Administrador, Atendente, Psicólogo, Cliente/paciente | 031, 032, 034 |
| **M5** | | | |
| UC-18 | Gerenciar Disponibilidade | Psicólogo | 035, 036, 037 |
| UC-19 | Criar Agendamento | Psicólogo, Atendente | 038, 039 |
| UC-20 | Confirmar Agendamento | Psicólogo, Atendente | 040 |
| UC-21 | Cancelar Agendamento | Psicólogo, Atendente | 041 |
| UC-22 | Registrar Situação do Agendamento | Psicólogo, Atendente | 042 |
| UC-23 | Consultar Agendamentos | Administrador, Psicólogo, Atendente, Cliente/paciente | 044, 045 |
| UC-24 | Enviar Notificação (extend de UC-19 e UC-21) | Serviço externo | 043 |
| **M6** | | | |
| UC-25 | Registrar Atendimento | Psicólogo | 046 |
| UC-26 | Preencher Registro de atendimento | Psicólogo | 047, 048, 058, 059 |
| UC-27 | Consultar Histórico | Psicólogo, Administrador, Atendente | 049, 050, 060 |
| UC-28 | Disponibilizar Informação ao Cliente/paciente | Psicólogo | 051 |
| UC-29 | Consultar Informação disponibilizada | Cliente/paciente | 052 |
| UC-30 | Registrar Auditoria (include nos casos de gestão e no acesso a Informação restrita) | sistema | 053 |
| **M7** | | | |
| UC-31 | Configurar Modelo de registro | Administrador | 054 a 057 |

**Observações**
- Usar "Criar Agendamento" em vez de "Agendar atendimento": no glossário, Atendimento (o encontro) e Agendamento (a reserva) são coisas diferentes.
- O RF-012 (verificar Permissão e Vínculo) não vira caso de uso: fica como nota no diagrama.
- UC-24 é extend e UC-30 é include; os outros 29 são casos de uso principais.
- Fazer um diagrama geral (casos principais) e um por módulo.
- O Administrador não se liga a UC-26 e, em UC-27, vê só dados administrativos (DEC-03).
- Os RF-001 a RF-060 estão na Etapa 2 (documento de requisitos).

> **Pendente (Função 1):** especificações textuais dos casos de uso UC-01 a UC-31.

## 2.5 Histórias de usuário e critérios de aceite

### 2.5.1 M1 — Histórias de usuário

Módulo M1 – Identidade e acesso. Formato: Como [ator], quero [ação], para [benefício]. Cada HU aponta para os RF que cobre. Os critérios de aceite estão no cartão "M1 – Critérios de Aceite".

**HU-001** (RF-001, RF-002) · Usuário de qualquer Perfil
Como Usuário de qualquer Perfil, quero entrar com identificador e Senha e ter a Sessão encerrada ao sair ou por inatividade, para que só eu use minha conta.

**HU-002** (RF-003) · Administrador
Como Administrador, quero criar Usuários com seus Perfis, para dar acesso às pessoas certas sem autocadastro.

**HU-003** (RF-004) · Usuário de qualquer Perfil
Como Usuário recém-criado, quero receber um e-mail de Ativação e definir minha própria Senha, para ativar a conta sem que ninguém conheça minha Senha.

**HU-004** (RF-005) · Usuário de qualquer Perfil
Como Usuário, quero redefinir minha Senha por e-mail, para recuperar o acesso se a esquecer.

**HU-005** (RF-006) · Usuário de qualquer Perfil
Como Usuário, quero alterar minha própria Senha, para trocá-la quando julgar necessário.

**HU-006** (RF-007) · Administrador
Como Administrador, quero bloquear e desbloquear um Usuário, para suspender ou restabelecer o acesso (por exemplo, de quem deixou a Organização).

**HU-007** (RF-008) · Administrador
Como Administrador, quero que a conta seja bloqueada após falhas consecutivas de Login, para reduzir o risco de acesso por tentativa e erro.

**HU-008** (RF-009) · Administrador
Como Administrador, quero criar, alterar e inativar Perfis, para ajustar os papéis da Organização sem perder histórico.

**HU-009** (RF-010) · Administrador
Como Administrador, quero atribuir e remover Perfis de um Usuário, para refletir a função atual de cada pessoa.

**HU-010** (RF-011) · Administrador
Como Administrador, quero definir as Permissões de cada Perfil, para controlar quem pode fazer o quê.

**HU-011** (RF-012) · Administrador
Como Administrador, quero que cada operação confira a Permissão e, quando aplicável, o Vínculo, para que ninguém acesse o que não lhe cabe.

### 2.5.2 M1 — Critérios de aceite

Módulo M1 – Identidade e acesso. Formato Dado / Quando / Então. Todos os dados são fictícios.
† = valor numérico a validar pelo grupo. ‡ = interpretação a confirmar. AJ = ajustes propostos na conversa original (não incluídos aqui).

**CA-001** (RF-001)
- **Dado** Usuário "ana.souza" Ativo, Perfil Atendente, com Senha válida
- **Quando** informa identificador e Senha corretos
- **Então** abre a Sessão e mostra só as funções permitidas ao Perfil

**CA-002** (RF-001)
- **Dado** Usuário com Senha incorreta, ou em "Pendente de ativação" ou "Bloqueado"
- **Quando** tenta o Login
- **Então** nenhuma Sessão é aberta e o sistema informa falha de autenticação

**CA-003** (RF-002)
- **Dado** Sessão aberta
- **Quando** o Usuário escolhe sair
- **Então** a Sessão encerra e toda tela protegida exige novo Login, inclusive pelo botão "voltar"

**CA-004** (RF-002, RNF-003)
- **Dado** Sessão aberta
- **Quando** fica 29 min† sem interação e executa uma operação; em seguida fica 31 min† sem interação e tenta outra
- **Então** a primeira operação é aceita; na segunda, a Sessão já encerrou e o sistema exige novo Login

**CA-005** (RF-003)
- **Dado** Administrador autenticado
- **Quando** cria o Usuário "carlos.lima" com e-mail fictício e Perfil Psicólogo
- **Então** o Usuário nasce em "Pendente de ativação", sem Senha definida

**CA-006** (RN-001)
- **Dado** tela de Login e Usuários com Perfil Psicólogo, Atendente e Cliente/paciente
- **Quando** procuram opção de cadastro ou tentam criar um Usuário
- **Então** a tela de Login não oferece cadastro e a criação é negada a esses Perfis

**CA-007** (RF-004)
- **Dado** Usuário "Pendente de ativação" com e-mail de Ativação enviado pelo Serviço externo
- **Quando** abre o link no prazo e define a Senha "Teste2026a"
- **Então** passa a "Ativo", consegue fazer Login, e o e-mail não continha Senha

**CA-008** (RN-003)
- **Dado** link de Ativação já usado, ou emitido há mais de 48 h†
- **Quando** o Usuário o acessa
- **Então** o acesso é recusado; quando o Administrador reenvia, o novo link vale 48 h† e um único uso

**CA-009** (RF-005)
- **Dado** Usuário Ativo com e-mail cadastrado
- **Quando** solicita redefinição e abre o link recebido do Serviço externo
- **Então** define nova Senha válida, a anterior deixa de funcionar e a Situação do Usuário não muda

**CA-010** (RF-006)
- **Dado** Usuário Ativo com Sessão aberta
- **Quando** informa nova Senha válida (RN-004)
- **Então** a Senha é alterada: Login com a antiga falha e com a nova é aceito

**CA-011** (RF-007)
- **Dado** Administrador e Usuário "carlos.lima" Ativo
- **Quando** bloqueia e depois desbloqueia o Usuário
- **Então** bloqueado, o Login é recusado; desbloqueado, volta a "Ativo" e o Login com a Senha existente é aceito

**CA-012** (RF-008, RN-005)
- **Dado** Usuário Ativo
- **Quando** informa Senha incorreta 5 vezes seguidas†
- **Então** a conta passa a "Bloqueado" e a 6ª tentativa, mesmo com a Senha correta, é recusada

**CA-013** (RN-005)
- **Dado** Usuário com 4 falhas seguidas†; outro Usuário bloqueado automaticamente
- **Quando** o primeiro acerta a Senha; o segundo usa a redefinição de Senha
- **Então** o primeiro segue "Ativo" com a contagem zerada; o segundo segue "Bloqueado" até o Administrador desbloquear ‡

**CA-014** (RF-009)
- **Dado** Administrador
- **Quando** cria o Perfil "Coordenador de área", altera o nome e o inativa
- **Então** o Perfil nasce Ativo, o novo nome aparece nas listas e, após a inativação, consta como Inativo

**CA-015** (RF-010)
- **Dado** Usuário com Perfil Atendente
- **Quando** o Administrador atribui o Perfil Psicólogo e remove o Atendente
- **Então** o Usuário passa a ter só o Perfil Psicólogo e as Permissões do Atendente deixam de valer já na operação seguinte

**CA-016** (RF-011)
- **Dado** Perfil Atendente sem a Permissão "inativar Cliente/paciente"
- **Quando** o Administrador a concede e depois a revoga
- **Então** com a Permissão o Atendente inativa Cliente/paciente; sem ela, a operação é negada

**CA-017** (RF-012, RN-006)
- **Dado** Psicóloga Julia com Permissão de consultar Registro de atendimento, Vínculo ativo com Bruno e nenhum com Clara
- **Quando** tenta acessar o Registro de Bruno e o de Clara
- **Então** o de Bruno é permitido e o de Clara, negado; um Atendente que tenta criar Perfil também é negado

**CA-018** (RN-006)
- **Dado** Usuário com Perfis Psicólogo e Atendente
- **Quando** executa operações de cada Perfil e depois o Administrador remove o Atendente
- **Então** com os dois, pode tudo que ambos permitem (Informação restrita sempre limitada pelo Vínculo); após a remoção, perde o que só o Atendente permitia

**CA-019** (RN-007)
- **Dado** Administrador autenticado
- **Quando** abre o cadastro de qualquer Usuário e os fluxos de criação e edição
- **Então** nenhuma tela exibe ou define a Senha de outro Usuário; a única via de nova Senha é a redefinição por e-mail do próprio Usuário

**CA-020** (RN-002)
- **Dado** Usuário "Pendente de ativação"; Usuário Ativo que foi bloqueado e desbloqueado
- **Quando** o Administrador tenta bloquear o Pendente ‡ e consulta a Situação do desbloqueado
- **Então** o Bloqueio do Pendente é recusado; o desbloqueado volta a "Ativo", nunca a "Pendente de ativação"; nenhuma tela oferece "Inativo" para Usuário

**CA-021** (RN-004)
- **Dado** Usuário definindo Senha
- **Quando** tenta "Abc1234" (7 caracteres), "abcdefgh" (sem números) e "abcd1234"
- **Então** as duas primeiras são recusadas indicando a regra violada; a terceira é aceita

**CA-022** (RN-008)
- **Dado** Perfil Atendente com 1 Usuário Ativo
- **Quando** o Administrador tenta inativar o Perfil, depois remove o Perfil desse Usuário (RF-010) e tenta de novo
- **Então** a primeira tentativa é recusada; a segunda é aceita

**CA-023** (RN-008)
- **Dado** Perfil Inativo
- **Quando** o Administrador tenta atribuí-lo a um Usuário e procura opção de excluir Perfil
- **Então** a atribuição é recusada e não existe exclusão de Perfil

**CA-024** (RN-009)
- **Dado** Administrador "admin.fic" autenticado
- **Quando** tenta bloquear a própria conta, pela tela de Usuários e pelas listas do painel
- **Então** ambas são recusadas e a conta segue "Ativo" (cláusula do último Administrador: ver AJ-02)

**CA-025** (RNF-001)
- **Dado** Usuário com Senha definida; dois Usuários que definem a mesma Senha
- **Quando** inspeciona-se o armazenamento, os registros, os e-mails enviados e as telas do Administrador
- **Então** a Senha não aparece em texto puro em nenhum ponto; só há hash com salt, e os dois hashes são diferentes

**CA-026** (RNF-002)
- **Dado** Plataforma em operação
- **Quando** uma requisição chega por canal não criptografado e outra por canal seguro
- **Então** a primeira é recusada ou redirecionada ao canal seguro; nenhum dado de Login trafega sem TLS

**CA-027** (RNF-004)
- **Dado** Perfil Atendente com a Permissão X, exigida em mais de um módulo
- **Quando** o Administrador revoga X uma única vez (RF-011)
- **Então** a negação vale imediatamente em todos os módulos e a revisão não encontra verificação de acesso fora do serviço de autorização

### 2.5.3 M2 — Histórias e critérios de aceite

Módulo M2 – Administração. † = valor a validar pelo grupo. ‡ = interpretação a confirmar. Dados fictícios.

#### Histórias de usuário

**HU-012** (RF-013) · Administrador
Como Administrador, quero um painel geral com totais, para acompanhar a Organização de relance.

**HU-013** (RF-014) · Administrador
Como Administrador, quero listar e pesquisar Usuários, Psicólogos e Clientes/pacientes com filtros, para localizar qualquer cadastro rapidamente.

**HU-014** (RF-015) · Administrador
Como Administrador, quero acionar as operações de gestão a partir do painel e das listas, para agir sem navegar por vários módulos.

**HU-015** (RF-016, RF-017) · Administrador
Como Administrador, quero consultar a Auditoria por Usuário, ação, objeto, período e resultado, vendo quem fez o quê e quando, para apurar incidentes e prestar contas.

#### Critérios de aceite

**CA-028** (RF-013)
- **Dado** 6 Usuários Ativos, 2 Pendentes de ativação e 1 Bloqueado; 4 Psicólogos ativos; 12 Clientes/pacientes Ativos e 3 Inativos; 5 Agendamentos hoje
- **Quando** o Administrador abre o painel
- **Então** o painel mostra exatamente esses totais

**CA-029** (RF-014)
- **Dado** cadastros fictícios variados
- **Quando** filtra Psicólogos por Situação "Ativo" e Área "Escolar", Usuários por Perfil, Clientes/pacientes por "Inativo", e pesquisa por nome
- **Então** cada lista mostra só os registros que atendem aos filtros e à pesquisa

**CA-030** (RF-015)
- **Dado** lista de Usuários
- **Quando** aciona "Bloquear" sobre "carlos.lima" e depois sobre a própria conta
- **Então** a primeira executa a mesma operação do RF-007; a segunda é recusada pela RN-009, com as mesmas regras e eventos de Auditoria de M1

**CA-031** (RF-016)
- **Dado** Auditoria com eventos de Usuários, ações, datas e resultados variados
- **Quando** filtra por Usuário "admin.fic", ação "Bloqueio", período 01/12/2026 a 07/12/2026 e resultado "sucesso"
- **Então** retorna todos os eventos que atendem a todos os filtros e nenhum outro

**CA-032** (RF-017, RN-011)
- **Dado** o Administrador bloqueou "carlos.lima" com sucesso e tentou bloquear a si mesmo (recusado)
- **Quando** consulta a Auditoria
- **Então** os dois eventos mostram quem, o quê, quando (data e hora), sobre qual objeto e com que resultado (sucesso e recusa)

**CA-033** (RN-010)
- **Dado** eventos na Auditoria
- **Quando** qualquer Perfil, inclusive o Administrador, procura editar ou excluir um evento
- **Então** nenhuma função permite e os eventos permanecem inalterados

**CA-034** (RN-012)
- **Dado** Administrador autenticado
- **Quando** consulta a Auditoria
- **Então** a própria consulta aparece como novo evento na consulta seguinte, com os campos da RN-011

**CA-035** (RN-013)
- **Dado** painel e listas do Administrador
- **Quando** o Administrador percorre todos
- **Então** só aparece Informação administrativa: nenhum Registro de atendimento, Senha ou hash

**CA-036** (RNF-005)
- **Dado** base de teste com 10.000 cadastros†
- **Quando** o Administrador abre o painel 10 vezes
- **Então** o tempo de carga é de até 3 s† em todas as medições

**CA-037** (RNF-006)
- **Dado** Auditoria com 100.000 eventos† ‡
- **Quando** filtra por período
- **Então** a resposta chega em até 3 s†

### 2.5.4 M3 — Histórias de usuário

Módulo M3 – Psicólogos. Os critérios de aceite estão no cartão "M3 – Critérios de Aceite".

**HU-016** (RF-018) · Administrador
Como Administrador, quero cadastrar um Psicólogo ligado a um Usuário com Perfil Psicólogo, para que ele atue com identificação profissional.

**HU-017** (RF-019) · Administrador
Como Administrador, quero alterar e inativar um Psicólogo, para manter o cadastro atualizado em mudanças e desligamentos.

**HU-018** (RF-020) · Psicólogo
Como Psicólogo, quero editar descrição e contatos do meu Perfil profissional, para mantê-lo atualizado sem depender do Administrador.

**HU-019** (RF-021) · Atendente
Como Atendente, quero ver nome e Áreas de Atuação dos Psicólogos, para orientar Agendamentos e o atendimento ao público.

**HU-020** (RF-021) · Cliente/paciente
Como Cliente/paciente, quero ver o Perfil profissional do meu Psicólogo, para saber quem me atende e em qual Área.

**HU-021** (RF-022) · Administrador
Como Administrador, quero criar, alterar e inativar Áreas de Atuação com seus Tipos de atendimento, para adaptar a Plataforma a cada área da Psicologia sem mudar o sistema.

**HU-022** (RF-023) · Administrador
Como Administrador, quero associar um Psicólogo a uma ou mais Áreas, para que ele atenda em todas em que atua.

**HU-023** (RF-024) · Administrador
Como Administrador, quero criar o Vínculo entre Psicólogo e Cliente/paciente com data de início, para definir formalmente quem acessa a Informação restrita de quem.

**HU-024** (RF-025) · Administrador
Como Administrador, quero encerrar um Vínculo e transferir o Cliente/paciente a outro Psicólogo, para manter a continuidade quando um Psicólogo sai ou muda de função.

**HU-025** (RF-026) · Psicólogo
Como Psicólogo, quero ver meus Clientes/pacientes vinculados com nome e contato, para organizar meu trabalho.

### 2.5.5 M3 — Critérios de aceite

Módulo M3 – Psicólogos. Formato Dado / Quando / Então. Dados fictícios. † = valor a validar. ‡ = interpretação a confirmar.

**CA-038** (RF-018)
- **Dado** Usuário "julia.mendes" com Perfil Psicólogo e sem cadastro profissional
- **Quando** o Administrador informa nome, registro "CRP 00/00001" (fictício), contatos e a Área "Clínica"
- **Então** o Psicólogo é criado "Ativo" e ligado ao Usuário; sem Usuário com Perfil Psicólogo, o cadastro é recusado

**CA-039** (RF-019)
- **Dado** Psicólogo sem Vínculos ativos
- **Quando** o Administrador altera o nome e depois o inativa
- **Então** o nome é atualizado e o Psicólogo passa a "Inativo"

**CA-040** (RF-020, RN-014)
- **Dado** Psicóloga Julia autenticada
- **Quando** altera descrição e contatos; tenta alterar nome e registro profissional; tenta editar o Perfil de outro Psicólogo
- **Então** a primeira alteração é gravada e as demais são negadas

**CA-041** (RF-021)
- **Dado** Administrador, Atendente e Cliente/paciente "bruno.alves" com Vínculo ativo com Julia e nenhum com Marcos
- **Quando** cada um consulta o Perfil profissional de Julia; Bruno tenta o de Marcos
- **Então** os três veem nome e Áreas de Julia; Bruno é negado no Perfil de Marcos

**CA-042** (RF-022)
- **Dado** Administrador
- **Quando** cria a Área "Esportiva" com os Tipos "Avaliação inicial" e "Acompanhamento", renomeia um Tipo e inativa a Área
- **Então** Área e Tipos nascem Ativos, o nome novo aparece e a Área consta como Inativa

**CA-043** (RF-023)
- **Dado** Julia com a Área "Clínica"
- **Quando** o Administrador associa também "Escolar"
- **Então** Julia passa a ter 2 Áreas

**CA-044** (RF-024)
- **Dado** Julia e Bruno, ambos Ativos
- **Quando** o Administrador cria o Vínculo com início em 01/12/2026
- **Então** o Vínculo fica "Ativo" com a data de início e Bruno aparece na lista de Julia

**CA-045** (RF-025)
- **Dado** Vínculo ativo Julia–Bruno
- **Quando** o Administrador transfere Bruno para o Psicólogo Marcos
- **Então** o Vínculo com Julia fica "Encerrado" com data de fim, o de Marcos nasce "Ativo" na mesma operação, e Julia perde o acesso à Informação restrita de Bruno

**CA-046** (RF-026)
- **Dado** Julia com 2 Vínculos ativos e 1 Encerrado
- **Quando** consulta seus Clientes/pacientes
- **Então** aparecem só os 2 ativos, com nome e contato, sem Informação restrita

**CA-047** (RNF-007)
- **Dado** Administrador
- **Quando** inicia inativar Psicólogo, encerrar Vínculo ou transferir Cliente/paciente e cancela na confirmação
- **Então** o sistema pede confirmação explícita antes de qualquer alteração; ao cancelar, nada muda

**CA-048** (RNF-008)
- **Dado** Plataforma implantada
- **Quando** o Administrador cria a Área "Jurídica" com 3 Tipos e associa Psicólogos
- **Então** a Área e os Tipos ficam utilizáveis sem alteração de código nem nova implantação

**CA-049** (RN-015)
- **Dado** Psicólogo ativo com 1 Área
- **Quando** o Administrador tenta remover essa Área ‡
- **Então** é recusado; com 2 Áreas, a remoção de uma é aceita

**CA-050** (RN-016)
- **Dado** Psicólogo com registro "CRP 00/00001"
- **Quando** o Administrador cadastra outro com o mesmo registro
- **Então** o cadastro é recusado por duplicidade

**CA-051** (RN-017)
- **Dado** Vínculo ativo Julia–Bruno
- **Quando** o Administrador tenta criar outro Vínculo ativo do mesmo par; depois encerra o primeiro e cria um novo
- **Então** o segundo ativo é recusado; após o encerramento o novo é aceito e o Encerrado permanece no histórico

**CA-052** (RN-018)
- **Dado** Julia com Vínculo "Encerrado" com Bruno
- **Quando** tenta acessar Informação restrita de Bruno; depois é criado novo Vínculo ativo e ela tenta de novo
- **Então** a primeira tentativa é negada e a segunda, permitida

**CA-053** (RN-019)
- **Dado** Psicólogo e Atendente; transferência para um Psicólogo de destino Inativo
- **Quando** os dois tentam criar, encerrar e transferir Vínculo; o Administrador transfere para o destino Inativo
- **Então** é negado a Psicólogo e Atendente; a transferência que falha deixa o Vínculo anterior "Ativo" (operação atômica)

**CA-054** (RN-020)
- **Dado** Julia com 2 Vínculos ativos
- **Quando** o Administrador tenta inativá-la
- **Então** é recusado; após encerrar ou transferir os 2, a inativação é aceita

**CA-055** (RN-021)
- **Dado** Área "Escolar" Inativa com um Atendimento existente
- **Quando** o Psicólogo tenta registrar novo Atendimento nela e consulta o existente
- **Então** o novo é recusado e o existente segue preservado e consultável

### 2.5.6 Ajustes propostos (AJ-01 a AJ-04)

Inconsistências encontradas ao escrever os critérios de aceite, com a proposta de correção. Se o grupo aceitar, os CA novos entram a partir do CA-056. O CA-024 já remete ao AJ-02.

**AJ-01**
- **Problema:** O RF-003 diz "quem tem Permissão" criar Usuário, mas a RN-001 diz que só o Administrador cria. Como o RF-011 permite dar Permissões a qualquer Perfil, outro Perfil poderia receber essa Permissão e violar a RN-001.
- **Proposta:** Reescrever o RF-003 para "ao Administrador" e declarar que a Permissão de criar Usuário não é atribuível a outro Perfil.

**AJ-02**
- **Problema:** A RN-009, na reescrita, exige "não bloquear o último Administrador ativo", mas o RF-008 bloqueia por 5 falhas qualquer conta, inclusive a do único Administrador, e pela RN-005 só o Administrador desbloqueia: ninguém reverteria. Além disso, a RN-009 não impede retirar o Perfil Administrador do último Administrador (RF-010). A falha vem da reescrita.
- **Proposta:** A RN-009 passa a valer para o Bloqueio manual e para remover ou inativar o Perfil Administrador do último Administrador ativo. Para o bloqueio automático, nova premissa PR-12: a Organização mantém ao menos 2 Administradores ativos.

**AJ-03**
- **Problema:** A RN-015 exige uma Área de Atuação por Psicólogo ativo, mas o RF-018 não pede Área no cadastro e o RF-022 permite inativar uma Área que seja a única de um Psicólogo.
- **Proposta:** O RF-018 exige ao menos uma Área. O RF-022 recusa inativar a única Área ativa de um Psicólogo ativo.

**AJ-04**
- **Problema:** A RN-011 define o conteúdo de um evento da Auditoria, mas nenhuma RN diz quais eventos são registrados. O OBJ-04 promete 100% das ações de gestão e dos acessos a Informação restrita, e hoje isso não é verificável.
- **Proposta:** Nova RN de eventos auditáveis: Login (sucesso e falha), Bloqueio e desbloqueio, criação e alteração de Usuário, Perfil, Permissão e Vínculo, e acesso a Informação restrita.

**Decisão do grupo (marcar):**
- [ ] AJ-01 aceito
- [ ] AJ-02 aceito
- [ ] AJ-03 aceito
- [ ] AJ-04 aceito

> **Pendente (Função 1):** HU e CA de M4 a M7 (RF-027 a RF-060) e testes conceituais.

