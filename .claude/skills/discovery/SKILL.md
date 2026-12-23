---
name: discovery
description: Pesquisa o assunto de um pedido e refina o requisito antes da implementação. Use sempre que for implementar uma feature, integração ou mudança de regra, ou quando o pedido chegar vago, mesmo que o usuário não peça discovery. Não altera código.
argument-hint: "<pedido, ticket ou assunto>"
---

# Discovery

No Codex, leia antes `.claude/skills/poteto-mode/codex.md`.

Pedido: $ARGUMENTS

Delegue ao agente `lstack-discovery` (papel `discovery` em `.claude/lstack/models.md`). Passe o `model` e o `effort` do papel na chamada; sem o arquivo, sugira `/setup-lstack` e siga com o modelo da sessão. Ele começa do zero: passe o pedido completo, o que já se conversou, a versão, os caminhos relevantes e o formato de saída abaixo.

## Saída

- **Problema:** o que se quer resolver, para quem e por quê.
- **Pesquisa:** o que importa para decidir, com fonte.
- **No projeto:** o que já existe, onde a mudança toca e o que reaproveitar, com `arquivo:linha`.
- **Requisito refinado:** regras numeradas, sem ambiguidade.
- **Critérios de aceite:** observáveis, incluindo erros e casos de borda.
- **Fora do escopo.**
- **Riscos e premissas.**
- **Perguntas em aberto:** só as que mudam a implementação, cada uma com opções e uma recomendação.

## Depois do agente

1. Confira no código as afirmações que decidem o escopo.
2. Se houver perguntas em aberto, faça-as com `AskUserQuestion` e incorpore as respostas. Não assuma a resposta.
3. Grave em `.lstack/<id>/requisito.md`.
4. Mostre o requisito refinado e os critérios de aceite. Só siga para a implementação com o acordo do usuário.

Se o usuário chamou só o discovery, pare aqui.
