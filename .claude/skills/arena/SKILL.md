---
name: arena
description: Três agentes propõem soluções diferentes para o mesmo problema e o coordenador escolhe a melhor. Use quando há mais de um caminho razoável para corrigir ou implementar.
argument-hint: "<problema>"
---

# Arena

No Codex, leia antes `.claude/skills/poteto-mode/codex.md`.

Problema: $ARGUMENTS

Rode na sessão principal.

## Antes de lançar

1. **Vale a arena?** Se só há um caminho razoável, não lance os agentes. Diga por que os outros não se sustentam e entregue o plano fechado.
2. **Critérios:** escreva de 3 a 6 critérios verificáveis para este problema. Inclua sempre: resolve a causa e respeita a restrição herdada. Os demais dependem do caso, como risco de regressão, tamanho e facilidade de backport. Não os mude depois de ler as propostas nem os mostre aos agentes.

## Propostas

Lance três agentes `lstack-investigador` **em paralelo**, com os modelos `arena-1`, `arena-2` e `arena-3`. Eles não editam código.

Todos recebem o mesmo dossiê (problema, causa raiz com evidência, restrição herdada, caso de verificação) e uma direção diferente. Nenhum vê a proposta dos outros.

1. **Mínima:** a menor mudança que resolve a causa.
2. **Estrutural:** corrige o desenho que permitiu o erro.
3. **Alternativa:** um caminho diferente dos anteriores (dados, configuração, outra camada).

Cada um devolve: ideia, arquivos e mudanças principais, como atende a restrição herdada, riscos, custo.

## Julgamento

Confira no código as afirmações que decidem a escolha. Compare em uma tabela, critério por critério, usando os critérios definidos antes de lançar.

Escolha uma base. Pode incorporar ideias das outras. Mostre a escolha e o motivo, e entregue um plano fechado.

Dentro do `/poteto-mode`, o plano volta ao playbook, que segue para o próximo passo (em bug e feature, a quebra em tasks). Fora dele, vai ao `lstack-implementador` quando o usuário pedir a implementação.
