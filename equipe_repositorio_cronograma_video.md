# Parte 8 — Equipe, repositório e gestão (Função 5)

**Objetivo.** Registrar quem fez o quê, onde estão os arquivos editáveis, como o trabalho foi versionado e como o grupo apresenta o projeto.

**Como ler.** 8.1 é o relatório de funções exigido pelo enunciado; 8.2 descreve o repositório; 8.3 traz o cronograma; 8.4, o roteiro do vídeo.

**Relação com o sistema.** É o processo que produziu o dossiê (ISO/IEC/IEEE 12207, 6.4) e a base da autoavaliação (6.6).

## 8.1 Relatório de funções

Os cinco integrantes e a atuação de cada um durante o projeto. A divisão foi por dono de artefato, do início ao fim.

| Função | Integrante | Atuação nas etapas |
|---|---|---|
| 1. Requisitos e Casos de Uso | Matheus de Jesus Nascimento | Etapa 1: Documento de Visão, Glossário, Mapa de stakeholders e atores e decisões DEC. Etapa 2: RF, RNF, RN, diagrama de contexto e lista de casos de uso. |
| 2. Domínio e Persistência | Diego Oliveira | Etapa 3: diagrama de classes, de objetos, DER, modelo relacional (22 tabelas), dicionário de dados, mapeamento objeto-relacional, herança e N:N, OO/SOLID e DDL MySQL com 30 testes (bônus). Entrega do dossiê da Parte 3. |
| 3. Comportamento | Yan Marques Soares | Etapa 4: diagramas de comunicação e sequência (UC-26), sequência (UC-19 e UC-27), atividades (UC-19) e estados (Agendamento). Também escreveu histórias de usuário e critérios de aceite na Etapa 2. |
| 4. Arquitetura, Qualidade e Normas | Poliana Jesus | Etapa 4: diagramas de pacotes, de componentes e de implantação; plano de qualidade e normas. |
| 5. Integração e Gestão | Heiner Robert Santos Saraiva | Etapa 5: dossiê único, matriz de rastreabilidade, revisão de consistência, repositório e README, controle de versão, cronograma, roteiro e edição do vídeo, relatório de funções. |

## 8.2 Repositório e controle de versão

O repositório tem uma pasta por função, com o arquivo editável de cada artefato.

```
00-dossie/
01-requisitos/
02-dominio-persistencia/
03-comportamento/
04-arquitetura-qualidade/
05-integracao-gestao/
imagens/
README.md
```

- Branch principal `main`; cada função trabalha em `f1-requisitos` a `f5-integracao` e só entra na `main` o que foi revisado.
- Commits no formato `fN: o que mudou (IDs afetados)`.
- A revisão cruzada em anel é feita por pull request, com o revisor do anel como reviewer.

| Revisor | Revisa | Pergunta de verificação |
|---|---|---|
| Função 1 | Função 2 | Os conceitos dos casos de uso aparecem no modelo de domínio? |
| Função 2 | Função 3 | As mensagens da sequência correspondem a operações das classes? |
| Função 3 | Função 4 | Estados e fluxos batem com componentes e pacotes? |
| Função 4 | Função 5 | As normas estão aplicadas corretamente na matriz e no dossiê? |
| Função 5 | Função 1 | Os IDs e os critérios de aceite estão completos e sem órfãos? |

## 8.3 Cronograma

O prazo de entrega ainda não estava confirmado no Trello (RE-06), então as datas são relativas ao dia da entrega (D).

| Quando | Marco | Situação |
|---|---|---|
| Etapa 1 | Visão, glossário, stakeholders, decisões | Concluído |
| Etapa 2 | RF, RNF, RN, casos de uso, HU e CA de M1 a M3 | Concluído (HU/CA de M4 a M7 pendentes) |
| Etapa 3 | Domínio e persistência | Concluído |
| Etapa 4 | Comportamento e arquitetura | Textos concluídos; revisão do grupo pendente |
| D-3 | Ensaio e gravação do vídeo | A fazer |
| D-2 | Edição do vídeo | A fazer |
| D-1 | Dossiê final em PDF, figuras inseridas, tag v1.0 no repositório | A fazer |
| D | Entrega | A fazer |

## 8.4 Roteiro do vídeo

Cada integrante fala da própria parte, com os mesmos termos do glossário. Duração total planejada: cerca de 9 a 10 minutos (ajustar ao limite do enunciado).

| Tempo | Quem | Fala | Tela |
|---|---|---|---|
| 0:00 a 0:30 | Função 5 | Abertura: o problema (cadastros em planilhas, permissões informais, sem trilha de Auditoria) e a questão central: como modelar uma Plataforma flexível e segura. | Título e diagrama de contexto |
| 0:30 a 2:30 | Função 1 | Os 5 atores, os 7 módulos, os 60 RF; DEC-01 (modelos de registro por Área) e DEC-03 (acesso por Perfil, Vínculo e Classificação); o Administrador não lê Informação restrita. | Casos de uso e lista de RF |
| 2:30 a 4:30 | Função 2 | Classes (herança só do Psicólogo; Perfis não são subclasses), Vínculo como relação N:N, 22 tabelas, mapeamento objeto-relacional, SOLID com PoliticaDeAcesso e ServicoEmail; DDL com 30 testes. | Classes, DER |
| 4:30 a 6:30 | Função 3 | Sequência do UC-26 (autorizar, Vínculo ativo, validar Campos, auditar); atividades do UC-19 com raias; estados do Agendamento (RN-028). | Sequência, atividades, estados |
| 6:30 a 8:00 | Função 4 | Aplicação web modular, Autorização e Auditoria sem ciclos; plano ISO 25010 com 9 características; normas e autoavaliação. | Componentes, tabela de QC |
| 8:00 a 9:30 | Função 5 | Rastreabilidade RF → UC → HU → CA → diagramas; o que a revisão cruzada encontrou e corrigiu (listarCampos, DEC-04); repositório; fechamento. | Matriz e repositório |

Edição: uma tela de título por bloco com nome e função; legenda com os IDs citados (RF, RN, UC); mostrar o diagrama enquanto a pessoa fala.

