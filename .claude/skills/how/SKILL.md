---
name: how
description: Investiga como um fluxo funciona de ponta a ponta e qual é a causa raiz de um comportamento. Use em "como funciona", "o que está acontecendo", "onde isso deve ficar", "em qual camada ou projeto isso entra" ou na fase de investigação de um bug. Não altera código.
argument-hint: "<fluxo, sintoma ou pergunta>"
---

# How

No Codex, leia antes `.claude/skills/poteto-mode/codex.md`.

Alvo: $ARGUMENTS

Delegue ao agente `lstack-investigador` (papel `investigador` em `.claude/lstack/models.md`). Passe o sintoma, a versão do cliente e o que já se sabe.

## O que o investigador faz

1. Segue o caminho real, da entrada (tela, endpoint, job) até o banco e as integrações.
2. Anota as regras que mudam o comportamento: condições, flags, configuração, dados, ordem, concorrência, cache.
3. Lista hipóteses de causa. Para cada uma: o que a confirma, o que a derruba e o resultado do teste.
4. Se há versão do cliente, lê o código da tag dela, não o da branch atual.

## Saída

- Fluxo em passos curtos, com `arquivo:linha`.
- Causa raiz, marcada como **provada** ou **provável**.
- Hipóteses descartadas e o motivo.
- O que precisa existir para o erro acontecer: dados, volume, configuração, perfil.
- Se a pergunta é onde o código deve ficar: a camada ou o projeto recomendado, quem já é dono de responsabilidade parecida (`arquivo:linha`) e por que não nos outros lugares possíveis.

## Fora do código

Quando o código está correto para o cenário, o erro só acontece em um cliente ou máquina, ou não reproduz, a investigação passa para a skill `diagnose`.
