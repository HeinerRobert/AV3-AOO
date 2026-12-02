# AV3 — Modelagem Orientada a Objetos de uma Plataforma para Psicólogos

Dossiê de modelagem (sem código) de uma plataforma que reúne psicólogos de várias Áreas de Atuação e controla quem acessa cada informação.

**Questão central:** como modelar uma Plataforma flexível (diferentes Áreas de Atuação) e segura, de modo que requisitos, regras, dados e critérios de qualidade descrevam o mesmo produto?

> Todos os dados de exemplo são **fictícios** (RE-03). Não há dados reais de pacientes neste repositório.

## Equipe e funções

| Função | Dono do artefato | Integrante |
|---|---|---|
| 1. Requisitos e Casos de Uso | Visão, glossário, stakeholders, contexto, RF/RNF/RN, HU, CA, casos de uso | Matheus de Jesus Nascimento |
| 2. Domínio e Persistência | Classes, objetos, DER, relacional, dicionário, mapeamento OR, OO/SOLID, DDL | Diego Oliveira |
| 3. Comportamento | Sequência, comunicação, atividades, estados | Yan Marques Soares |
| 4. Arquitetura, Qualidade e Normas | Pacotes, componentes, implantação, ISO 25010/25019/12207/330xx | Poliana Jesus |
| 5. Integração e Gestão | Dossiê único, matriz de rastreabilidade, revisão, repositório, vídeo, relatório de funções | Heiner Robert Santos Saraiva |

O relatório de funções está na seção 8.1 do dossiê e em `05-integracao-gestao/equipe_repositorio_cronograma_video.md`.

## Estrutura do repositório

Cada pessoa mantém o arquivo editável do seu artefato na pasta da sua função.

```
.
├── README.md
├── 00-dossie/                       # dossiê único (docx e pdf)
├── 01-requisitos/                   # Função 1: Partes 1 e 2 (texto consolidado do Trello)
├── 02-dominio-persistencia/         # Função 2 (arquivos editáveis do Diego)
│   ├── diagrama_classes_dominio_editavel.mmd
│   ├── diagrama_objetos_editavel.mmd
│   ├── der_logico.mmd
│   ├── modelo_relacional.md
│   ├── dicionario_de_dados.md
│   ├── mapeamento_objeto_relacional.md
│   ├── principios_oo_solid.md
│   ├── *_web.svg
│   ├── dossie_funcao2_dominio_e_persistencia.(docx|pdf)
│   └── bonus-ddl/ (ddl_mysql_v1.sql, ddl_mysql_v1_testado.sql)
├── 03-comportamento/                # Função 3: texto da Parte 4 (adicionar os .drawio e .mmd)
├── 04-arquitetura-qualidade/        # Função 4: Partes 5 e 6 (adicionar os .drawio)
├── 05-integracao-gestao/            # Função 5: matriz, revisão, equipe, cronograma e vídeo
└── imagens/                         # PNG dos diagramas para o dossiê
```

**Ainda não estão no repositório:** os arquivos editáveis das Funções 1, 3 e 4 (`.drawio` de contexto, casos de uso, comunicação, atividades, componentes; `.mmd` de sequência e estados) e as imagens desses diagramas. Estão anexados ao Trello; basta baixar e colocar na pasta da função.

## Como contribuir (controle de versão)

- Branch principal: `main`. Só entra na `main` o que já foi revisado.
- Cada função trabalha em branch própria: `f1-requisitos`, `f2-dominio`, `f3-comportamento`, `f4-arquitetura`, `f5-integracao`.
- Mensagem de commit: `fN: o que mudou (IDs afetados)`. Exemplo: `f3: sequência UC-26 inclui listarCampos (RF-058)`.
- Quando um arquivo mudar de versão, mantenha o nome com sufixo `_vN` só se o Trello já usa esse padrão (ex.: `der_logico_v4.mmd`); a versão anterior fica no histórico do Git.
- Pull request sempre com o **revisor do anel** (abaixo) como reviewer.

## Revisão cruzada em anel

| Revisor | Revisa | Pergunta de verificação |
|---|---|---|
| Função 1 | Função 2 | Os conceitos dos casos de uso aparecem no modelo de domínio? |
| Função 2 | Função 3 | As mensagens da sequência correspondem a operações das classes? |
| Função 3 | Função 4 | Estados e fluxos batem com componentes e pacotes? |
| Função 4 | Função 5 | As normas estão aplicadas corretamente na matriz e no dossiê? |
| Função 5 | Função 1 | Os IDs e os critérios de aceite estão completos e sem órfãos? |

> Atenção: o anel acima segue o PDF de divisão de funções (revisor → revisado). Os cartões de domínio no Trello dizem "Revisor (anel): Função 3", o que inverte o sentido para a Função 2 (pelo PDF, quem revisa a Função 2 é a Função 1, e a Função 2 revisa a Função 3). Corrijam o Trello ou combinem outro anel e atualizem aqui.

## Decisões já tomadas

| ID | Decisão |
|---|---|
| DEC-01 | Modelos de registro por Área de Atuação (inovação) |
| DEC-02 | 5 atores: Administrador, Psicólogo, Atendente, Cliente/paciente, Serviço externo (e-mail) |
| DEC-03 | Acesso por Perfil × Vínculo × Classificação da informação; o Administrador não lê Informação restrita |
| DEC-04 | Agendamento guarda `vinculo_id` (FK composta); o Atendimento **não** guarda (decidido pela Função 2) |
| DEC-05 | "Usuário de qualquer Perfil" nas HU = ACT-01 a ACT-04 |
| DEC-06 | Último Administrador (RN-009) e premissa PR-12 |
| DEC-07 | Eventos obrigatórios da Auditoria (RN-053) |
| DEC-08 | Cancelamento automático de Agendamentos ao encerrar/transferir Vínculo (RN-050) |

## Como gerar o dossiê único

1. Cada dono mantém no seu arquivo as 3 partes pedidas: **objetivo**, **como ler** e **relação com o sistema**.
2. A Função 5 junta as seções na ordem do índice do dossiê, insere as imagens de `imagens/` e confere a matriz.
3. Exportar para PDF e salvar em `00-dossie/`.

## Prazos

Prazo de entrega: **a confirmar com o professor** (RE-06 do Trello). Cronograma na seção 8.3 do dossiê.
