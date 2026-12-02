# Plataforma para Psicólogos — Modelagem Orientada a Objetos (AV3)

Dossiê de modelagem, **sem código**, de uma plataforma web que reúne psicólogos de várias Áreas de Atuação, organiza agenda e atendimento e controla quem acessa cada informação.

**Questão central:** como modelar uma Plataforma flexível (diferentes Áreas de Atuação) e segura, de modo que requisitos, regras, dados e critérios de qualidade descrevam o mesmo produto?

> Todos os dados de exemplo são **fictícios**. Este repositório não contém dados reais de pacientes.

## Em números

| Item | Quantidade |
|---|---|
| Requisitos funcionais (RF) | 60, em 7 módulos (M1 a M7) |
| Requisitos não funcionais (RNF) | 21 |
| Regras de negócio (RN) | 53 |
| Casos de uso (UC) | 31, com 5 atores |
| Tabelas no modelo relacional | 22 (31 chaves estrangeiras, 20 CHECKs) |
| Testes do script DDL | 30 (10 válidos e 20 violações) |
| Características de qualidade (ISO/IEC 25010:2023) | 9 |

## Dossiê

O documento principal está em [`00-dossie/`](00-dossie/), em PDF e Word. Ele segue esta ordem:

| Parte | Conteúdo |
|---|---|
| 1 | Visão, glossário, stakeholders, diagrama de contexto e decisões |
| 2 | RF, RNF, RN, casos de uso, histórias de usuário e critérios de aceite |
| 3 | Classes, objetos, DER, modelo relacional, dicionário de dados, mapeamento objeto-relacional, OO/SOLID e DDL |
| 4 | Diagramas de sequência, comunicação, atividades e estados |
| 5 | Pacotes, componentes e implantação |
| 6 | ISO/IEC 25010, 25019, 12207, família 330xx, normas retiradas e atuais, autoavaliação do processo |
| 7 | Rastreabilidade e revisão de consistência |
| 8 | Equipe, repositório, cronograma e roteiro do vídeo |

Cada artefato traz **objetivo**, **como ler** e **relação com o sistema**.

## Equipe

| Função | Responsabilidade | Integrante |
|---|---|---|
| 1. Requisitos e Casos de Uso | Visão, glossário, stakeholders, contexto, RF/RNF/RN, HU, critérios de aceite, casos de uso | Matheus de Jesus Nascimento |
| 2. Domínio e Persistência | Classes, objetos, DER, relacional, dicionário, mapeamento OR, OO/SOLID, DDL | Diego Oliveira |
| 3. Comportamento | Sequência, comunicação, atividades, estados | Yan Marques Soares |
| 4. Arquitetura, Qualidade e Normas | Pacotes, componentes, implantação, ISO 25010/25019/12207/330xx | Poliana Jesus |
| 5. Integração e Gestão | Dossiê único, matriz de rastreabilidade, revisão de consistência, repositório, vídeo, relatório de funções | Heiner Robert Santos Saraiva |

A atuação de cada integrante por etapa está na seção 8.1 do dossiê.

## Estrutura do repositório

```
.
├── README.md
├── 00-dossie/                    # dossiê único (PDF e Word)
├── 01-requisitos/                # Partes 1 e 2 em Markdown
├── 02-dominio-persistencia/      # Parte 3: arquivos editáveis
│   ├── diagrama_classes_dominio_editavel.mmd
│   ├── diagrama_objetos_editavel.mmd
│   ├── der_logico.mmd
│   ├── modelo_relacional.md
│   ├── dicionario_de_dados.md
│   ├── mapeamento_objeto_relacional.md
│   ├── principios_oo_solid.md
│   ├── *_web.svg
│   └── bonus-ddl/                # ddl_mysql_v1.sql e ddl_mysql_v1_testado.sql
├── 03-comportamento/             # Parte 4
├── 04-arquitetura-qualidade/     # Partes 5 e 6
├── 05-integracao-gestao/         # matriz de rastreabilidade, revisão, equipe, cronograma e vídeo
└── imagens/                      # PNG dos diagramas
```

Os diagramas `.mmd` são Mermaid: abra em <https://mermaid.live> ou cole em um bloco ```` ```mermaid ```` no GitHub. Os `.drawio` abrem em <https://app.diagrams.net>.

## Rastreabilidade

A planilha [`05-integracao-gestao/Matriz_de_Rastreabilidade_AV3.xlsx`](05-integracao-gestao/Matriz_de_Rastreabilidade_AV3.xlsx) liga cada RF a caso de uso, história de usuário, critério de aceite, regras, diagramas de comportamento, classes, tabelas e componente. Tem também as abas RNF → característica de qualidade, casos de uso, cobertura e lacunas.

## Banco de dados (bônus)

O script cria o banco `plataforma_psicologia` e exige **MySQL 8.0.16 ou superior** (o `CHECK` só é aplicado a partir dessa versão).

```bash
# 1. criar as tabelas
mysql -u <usuario> -p < 02-dominio-persistencia/bonus-ddl/ddl_mysql_v1.sql

# 2. rodar os testes, em banco vazio (cada bloco informa o resultado esperado)
mysql -u <usuario> -p --force < 02-dominio-persistencia/bonus-ddl/ddl_mysql_v1_testado.sql
```

## Decisões de modelagem

| ID | Decisão |
|---|---|
| DEC-01 | Modelos de registro por Área de Atuação (Modelo, Campo, Tipo, Obrigatoriedade, Classificação) |
| DEC-02 | 5 atores: Administrador, Psicólogo, Atendente, Cliente/paciente e Serviço externo (e-mail) |
| DEC-03 | Acesso por Perfil × Vínculo × Classificação da informação; o Administrador não lê Informação restrita |
| DEC-04 | O Agendamento guarda `vinculo_id` (chave composta); o Atendimento não guarda |
| DEC-05 | "Usuário de qualquer Perfil" nas histórias de usuário = os quatro atores humanos |
| DEC-06 | Regra do último Administrador (RN-009) |
| DEC-07 | Eventos obrigatórios da Auditoria (RN-053) |
| DEC-08 | Cancelamento automático de Agendamentos ao encerrar ou transferir um Vínculo (RN-050) |

## Como trabalhamos

- Branch principal `main`; cada função trabalha em `f1-requisitos`, `f2-dominio`, `f3-comportamento`, `f4-arquitetura` ou `f5-integracao`. Só entra na `main` o que foi revisado.
- Commits no formato `fN: o que mudou (IDs afetados)`, por exemplo `f3: sequência UC-26 inclui listarCampos (RF-058)`.
- Revisão cruzada em anel por pull request:

| Revisor | Revisa | Pergunta de verificação |
|---|---|---|
| Função 1 | Função 2 | Os conceitos dos casos de uso aparecem no modelo de domínio? |
| Função 2 | Função 3 | As mensagens da sequência correspondem a operações das classes? |
| Função 3 | Função 4 | Estados e fluxos batem com componentes e pacotes? |
| Função 4 | Função 5 | As normas estão aplicadas corretamente na matriz e no dossiê? |
| Função 5 | Função 1 | Os IDs e os critérios de aceite estão completos e sem órfãos? |

## Pendências conhecidas

Detalhadas na seção 7.5 do dossiê e na aba **Lacunas** da matriz:

- Histórias de usuário, critérios de aceite e testes conceituais para RF-027 a RF-060 (M4 a M7).
- Especificações textuais dos 31 casos de uso.
- Definir como tratar "Usuário pendente" (UC-03) e "sistema" (UC-30) frente aos 5 atores do DEC-02.
- Desenhar no diagrama de componentes a interface do M3 para o M5 (DEC-08).
- Pontos a confirmar com o professor: RN-031, RN-033, limite de 3 reenvios de e-mail (RNF-013) e prazo de guarda dos registros (RN-042).

## Termos usados

Plataforma, Perfil, Vínculo, Agendamento, Atendimento, Área de Atuação, Classificação da informação e demais termos estão definidos no glossário da Parte 1 do dossiê.
