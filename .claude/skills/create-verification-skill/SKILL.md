---
name: create-verification-skill
description: Cria o passo a passo executável para reproduzir um bug ou validar uma feature na aplicação rodando, como o QA faria, e corrige a skill verify-<app> desatualizada. Use antes de corrigir, para preparar a verificação de um projeto, ou quando a verificação falhar por causa da própria skill ou do script.
argument-hint: "<id e descrição do problema, ou vazio para preparar o projeto>"
---

# Create verification skill

No Codex, leia antes [codex.md](../poteto-mode/codex.md).

Alvo: $ARGUMENTS

São duas peças.

## 1. Skill do projeto

Se não existir `.claude/skills/verify-<app>/SKILL.md`, crie. Descubra no repositório e em `.claude/lstack/project.md`. A skill gerada tem frontmatter (`name`, `description`) e estas seções:

- **Subir:** comandos para rodar a aplicação em uma tag, branch ou commit, usando `git worktree` para não mexer no checkout atual. Banco próprio para a execução.
- **Conferir:** como provar que a instância no ar é a versão pedida.
- **Dados:** como criar a massa, inclusive volume grande, por script repetível.
- **Operar:** a ferramenta que o agente usa (navegador, chamadas HTTP, automação de desktop) e como fazer login e navegar.
- **Evidências:** capturas, respostas, logs e consultas, salvos em `.lstack/<id>/evidencias/<sha>/`.
- **Limpar:** derruba só o que a execução criou. Nunca apaga as evidências.

Antes de entregar, rode a skill inteira uma vez: subir, conferir, criar os dados, operar ao menos um fluxo real como o usuário faria, salvar a evidência e limpar. Depois da limpeza, confirme que a evidência continua no caminho indicado. Se algo falhar, limpe, corrija e rode de novo. Skill que nunca rodou não está pronta. Se a aplicação não puder rodar nesta máquina (por exemplo, só Windows), diga e registre onde ela precisa rodar.

Nunca aponte para banco ou ambiente de produção.

### Se já existir

Antes de escrever o caso, veja o que mudou na aplicação desde a última edição da skill, com `git log` e `git diff` a partir do último commit dela. Sem commit da skill, confira direto no código. Olhe só o que a skill afirma: comandos, portas, compose, configuração, login, rotas e seletores.

Corrija o que estiver errado e rode de novo a parte corrigida. Se nada mudou, siga para o caso.

## 2. Caso da tarefa (um por pedido)

Grave em `.claude/skills/verify-<app>/cases/<id>.md`:

- **Versões:** a do cliente e a última.
- **Pré-condições:** dados, volume, configuração e perfil.
- **Passos:** numerados, cada um com o comando ou a ação exata.
- **Esperado** e **sintoma do defeito:** observáveis, sem ambiguidade.
- **Guarda:** a restrição herdada que o `why` encontrou.
- **Vizinhos:** fluxos próximos que não podem quebrar.

## Prova

O agente `lstack-verificador` executa o caso. Para bug, ele precisa dar FAIL com o sintoma descrito antes da correção. Um caso que passa com o bug presente está errado: ajuste dados e condições. Nos outros tipos de pedido, o resultado esperado antes da mudança é a linha de base do playbook do `/poteto-mode`.

Entregue também o passo a passo em linguagem de QA, para anexar ao ticket.

### Quando a verificação falha

Antes de culpar o código, descubra de quem é a falha, com evidência:

| causa | o que fazer |
| --- | --- |
| a skill ou o script (porta, seletor, espera, massa) | corrija e rode de novo |
| a aplicação mudou de propósito | aponte o commit, o PR ou o requisito que mudou o comportamento e atualize o caso |
| a aplicação está errada | é FAIL. Não mexa no caso |

- Quem corrige é o coordenador, não o verificador, e só dentro de `.claude/skills/verify-<app>/`.
- Corrigir o script não muda o **Esperado** nem o **sintoma do defeito**. Não afrouxe uma conferência para o caso passar.
- Se a correção muda o que o caso mede ou confere, rode também a linha de base de novo: os dois lados usam o mesmo roteiro.
- Se for para o git, vai em commit próprio, separado do código da aplicação.
- Na dúvida entre mudança de propósito e regressão, pergunte ao usuário.
