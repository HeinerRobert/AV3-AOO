# Parte 5 — Arquitetura (Função 4)

**Objetivo.** Mostrar como a Plataforma é organizada em pacotes e componentes e onde cada parte roda, com dependências sem ciclos (QC-04).

**Como ler.** O diagrama de pacotes agrupa classes por responsabilidade; o de componentes mostra os módulos M1 a M7, as interfaces e as dependências; o de implantação mostra os nós onde a aplicação, o banco e o serviço de e-mail executam.

**Relação com o sistema.** A arquitetura é uma aplicação web modular em um bloco só, com os módulos M1 a M7 como componentes lógicos (não microsserviços). Autorização e Auditoria acessam os dados só por Repositórios, e o e-mail é acessado por uma interface única e substituível (QC-08).

## 5.1 Diagrama de pacotes

> **[Inserir figura: Diagrama de pacotes (F4-01-pacotes.png)]**


## 5.2 Diagrama de componentes

> **[Inserir figura: Diagrama de componentes (Visão geral)]**

Diagrama de componentes da Plataforma (aplicação web modular). Mostra os componentes, as interfaces e as dependências planejadas, sem ciclos (regra de consistência 9). Arquivos: diagrama_de_componentes.drawio (editável), componentes.png e componentes.mmd (Mermaid).

**Componentes, interfaces e requisitos atendidos**

| Componente | Responsabilidade | Interface | Requisitos |
| --- | --- | --- | --- |
| Interface Web | Telas para os 4 atores humanos; chama os casos de uso da Aplicação | usa os módulos | RNF-014 |
| M1 Identidade e acesso | Login, Sessão, Usuários, Perfis, Ativação e Bloqueio | requer IServicoEmail | RF-001 a RF-011 |
| M2 Administração | Painel, listas consolidadas e consulta à Auditoria | requer M1, M3 e M4 | RF-013 a RF-017 |
| M3 Psicólogos | Perfil profissional, Áreas de Atuação e Vínculos | requer M1 | RF-018 a RF-026 |
| M4 Clientes/pacientes | Cadastro administrativo e Responsável legal | requer M1 | RF-027 a RF-034 |
| M5 Agenda | Disponibilidade e Agendamento | requer M3, M4 e IServicoEmail | RF-035 a RF-045 |
| M6 Atendimento | Atendimento, Registro e Histórico | requer M5, M3, M4 e M7 | RF-046 a RF-053 |
| M7 Modelos de registro | Modelo, Campo e Versão do Modelo | requer M3 | RF-054 a RF-060 |
| Serviço de Autorização | Verifica Permissão e Vínculo em toda operação | fornece IAutorizacao | RF-012, RNF-004 |
| Serviço de Auditoria | Registra eventos da Auditoria; não editável | fornece IAuditoria | RF-053, RN-010, RN-011 |
| Repositórios | Acesso aos dados | fornece IRepositorio | RNF-001 |
| Gateway de E-mail | Envia Ativação, redefinição de Senha e Notificação | fornece IServicoEmail | RNF-013 |
| Banco relacional | Persistência (DER e modelo relacional) | usado só pelos Repositórios | |
| Serviço de e-mail (externo) | Entrega os e-mails (ACT-05) | usado pelo Gateway | |

**Decisões a defender**
- Aplicação web modular em um bloco só, com os módulos M1 a M7 como componentes lógicos (não microsserviços).
- Autorização e Auditoria acessam os dados só pelos Repositórios, para não depender de M1 e evitar ciclo.
- A seta "todos os módulos" (Autorização, Auditoria, Repositório) sai da caixa da Aplicação, para não desenhar 21 setas.
- Interface como círculo (fornecida) + seta tracejada de uso. Opção: trocar por bola e soquete se o professor exigir.

**Pendências**
- [ ] Anexar o PNG e o .drawio ao cartão
- [ ] Confirmar com o grupo que a arquitetura é modular em um bloco só
- [ ] Decidir a notação das interfaces (círculo + seta ou bola e soquete)
- [ ] Salvar o .drawio no repositório (arquivo editável)

## 5.3 Diagrama de implantação

> **[Inserir figura: Diagrama de implantação (F4-03-implantacao.png)]**


