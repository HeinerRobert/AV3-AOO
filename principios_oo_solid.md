# Princípios de orientação a objetos e SOLID

Aplicados ao diagrama de classes de domínio (`diagrama_classes_dominio_v3`). Cada princípio traz a evidência no modelo, o requisito que o sustenta e, quando existe, a limitação.

## Objetivo

Mostrar que o modelo de domínio não é só um desenho: suas classes foram divididas e ligadas por princípios de projeto, com decisões justificadas. A equipe de implementação pode seguir essas decisões sem redescobrir os porquês.

## Como ler

- A seção 1 cobre os princípios gerais de OO, a seção 2 cobre os cinco princípios SOLID, e a seção 3 junta as decisões de projeto com suas alternativas descartadas.
- Cada item tem **Evidência** (onde aparece no diagrama), **Requisito** (de onde vem) e, quando houver, **Limite** (o que o modelo ainda não mostra).

---

## 1. Princípios de orientação a objetos

### 1.1 Abstração
- **Evidência:** `ModeloRegistro`, `CampoModelo` e `Opcao` abstraem "o formulário de uma Área" sem fixar os campos no código. `Perfil` e `Permissao` abstraem "o que alguém pode fazer" sem fixar papéis.
- **Requisito:** DEC-01, RNF-017, RN-008.

### 1.2 Encapsulamento
- **Evidência:** todos os atributos do diagrama são privados (`-`), e o estado só muda por operações públicas (`+`) que aplicam as regras:
  - `senhaHash` só muda por `ativar()`, `alterarSenha()` e `redefinirSenha()`;
  - `Usuario.status` só muda por `ativar()`, `bloquear()` e `desbloquear()` (RN-002);
  - `Agendamento.situacao` só muda por `confirmar()`, `cancelar()`, `marcarRealizado()` e `marcarFaltou()` (RN-028);
  - `ValorCampo.disponibilizado` só muda por `disponibilizarAoCliente()` (RN-041).
- **Requisito:** RE-04 e RNF-001 (senha nunca exposta), RN-002 e RN-028 (transições de estado).

### 1.3 Coesão
- **Evidência:** cada classe trata de um assunto. `Usuario` cuida da conta, `Sessao` do período autenticado e `TokenUsuario` do link de ativação e redefinição, em classes separadas. `Disponibilidade` (quando o psicólogo atende) é separada de `Agendamento` (a reserva de um cliente).

### 1.4 Baixo acoplamento
- **Evidência:**
  - Nenhuma regra de acesso fica espalhada pelos módulos: todos consultam a `PoliticaDeAcesso`.
  - O e-mail é acessado pela interface `ServicoEmail`, e não por um provedor específico.
  - A `PoliticaDeAcesso` depende só de `Usuario`, `Vinculo` e `CampoModelo`, os três eixos da DEC-03.
- **Requisito:** RNF-004, QC-04 e QC-08.
- **Limite:** `Agendamento` se liga a Psicólogo, Cliente/paciente, Disponibilidade e Vínculo. É um acoplamento alto, mas necessário: são as regras RN-029 e RN-031, e as FKs compostas impedem divergência entre eles.

### 1.5 Herança só onde há "é um"
- **Evidência:** só `Psicologo` herda de `Usuario`. Um Psicólogo **é um** Usuário e tem atributos e comportamento próprios (registro profissional, descrição, contato, inativação).
- **Por que não Administrador e Atendente:** não têm nada próprio que o `Perfil` já não resolva. Se fossem subclasses, o Administrador teria de **proibir** o que o Usuário permite (ler Informação restrita, DEC-03), o que contraria o contrato da superclasse.

### 1.6 Polimorfismo por contratos
- **Evidência:** duas interfaces. `ServicoEmail` (`enviar`) permite trocar o provedor de e-mail sem mudar quem envia. `ValidadorCampo` (`tipo`, `validar`) permite que cada tipo de Campo tenha a sua própria validação: `CampoModelo` valida o valor chamando o validador do seu tipo, sem testar o tipo com condicionais.
- **Requisito:** QC-08 (e-mail), RNF-018 e RF-059 (validação por tipo).

### 1.7 Composição para ciclo de vida dependente
- **Evidência:** o losango preenchido aparece onde a parte não existe sem o todo:
  - `Usuario` ◆ `TokenUsuario`
  - `Psicologo` ◆ `Disponibilidade`
  - `AreaAtuacao` ◆ `TipoAtendimento`
  - `Atendimento` ◆ `RegistroAtendimento`
  - `RegistroAtendimento` ◆ `ValorCampo`
  - `ModeloRegistro` ◆ `CampoModelo`
  - `CampoModelo` ◆ `Opcao`
- **Onde não é composição:** `Vinculo` liga duas classes independentes (Psicólogo e Cliente/paciente) e tem vida própria; `Agendamento` aponta para `Disponibilidade` sem ser parte dela. Essas são associações.

---

## 2. SOLID

### S: responsabilidade única
- **Evidência:**
  - `PoliticaDeAcesso` tem uma única razão para mudar: a regra de quem acessa o quê (Perfil, Vínculo e Classificação).
  - `RegistroAuditoria` só registra eventos.
  - `Vinculo` concentra a relação Psicólogo–Cliente em vez de espalhá-la nas duas classes.
  - A decisão de acesso **não** fica em `Usuario`: `possuiPermissao()` só consulta os Perfis, e a decisão final (inclusive Vínculo e Classificação) é da `PoliticaDeAcesso`.
- **Requisito:** RNF-004, QC-04.

### O: aberto para extensão, fechado para modificação
- **Evidência:** criar uma nova Área de Atuação, com seu Modelo, seus Campos e suas Opções, é só inserir dados. Nenhuma classe muda.
- **Decisão:** em vez de uma subclasse por Área (`RegistroClinico`, `RegistroEscolar`...), o modelo usa `ModeloRegistro` e `CampoModelo` como dados. É a decisão que permite à Plataforma ser flexível.
- **Requisito:** DEC-01, RNF-008, RNF-017, QC-05.
- **Evidência (tipos de Campo):** um novo **tipo** de Campo exige só uma nova implementação de `ValidadorCampo` e o registro do tipo (RNF-018, RN-045), sem modificar os validadores existentes nem o fluxo de preenchimento do Registro.
- **Limite:** o registro do tipo inclui acrescentar o valor ao `CHECK` da coluna `campo_modelo.tipo` no banco, por isso o RNF-018 diz "apenas uma nova classe e o registro do tipo", e não só a classe.

### L: substituição de Liskov
- **Evidência:** onde se espera um `Usuario`, pode-se usar um `Psicologo`: ele aceita as mesmas operações (`autenticar`, `bloquear`, `alterarSenha`...) sem enfraquecer nenhuma regra da superclasse (senha, estados da conta).
- **Evidência indireta:** Administrador e Atendente **não** são subclasses justamente para não violar esse princípio (ver 1.5).
- **Limite:** com uma única subclasse, o princípio é respeitado de forma simples, e não é testado por vários casos.

### I: segregação de interfaces
- **Evidência:** `ServicoEmail` tem uma única operação, `enviar`. Quem usa e-mail não é obrigado a depender de nada além disso. Outros canais, como SMS, que estão fora do escopo (FE-05), seriam interfaces separadas.
- **Requisito:** QC-08, FE-05.

### D: inversão de dependência
- **Evidência:** `Usuario` depende da **abstração** `ServicoEmail` (ativação e redefinição de senha), e não de um provedor concreto. O provedor implementa a interface.
- **Evidência (validação):** `CampoModelo` depende da abstração `ValidadorCampo`, e não das validações concretas de texto, número, data, lista e sim/não.
- **Requisito:** PR-10, QC-08, RNF-013 (a falha do e-mail não impede o Agendamento) e RNF-018.

---

## 3. Decisões de projeto e alternativas descartadas

| Decisão | Alternativa descartada | Por que a escolhida |
|---|---|---|
| Administrador, Atendente e Cliente/paciente são Perfis | Subclasses de Usuário | Não têm atributos nem comportamento próprios; subclasses duplicariam o Perfil e o Administrador teria de proibir o que o Usuário permite (LSP) |
| `PoliticaDeAcesso` como serviço único | Regras de acesso dentro de cada módulo | Evita regra duplicada e inconsistente (RNF-004) e concentra os três eixos da DEC-03 |
| `Vinculo` como classe própria | Associação N:N sem atributos | A relação tem início, fim e situação, e é condição de acesso (RN-018) |
| Modelos de registro como dados | Uma subclasse de Registro por Área | Nova Área sem alterar código (OCP, RNF-017) |
| `ServicoEmail` como interface | Chamar o provedor direto | Provedor substituível (DIP, QC-08) |
| `ValidadorCampo` como interface, com uma implementação por tipo de Campo | Um bloco de condicionais por tipo dentro de `CampoModelo` | Novo tipo de Campo sem modificar o que já existe (OCP, RNF-018) |
| `Sessao` e `TokenUsuario` separados de `Usuario` | Guardar tudo em `Usuario` | Ciclos de vida diferentes; mantém `Usuario` coeso |
