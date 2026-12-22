---
name: arena
description: Três agentes propõem soluções diferentes para o mesmo problema e o coordenador escolhe a melhor. Use quando há mais de um caminho razoável para corrigir ou implementar.
argument-hint: "<problema>"
---

# Arena

Problema: $ARGUMENTS

Rode na sessão principal. Lance três agentes `lstack-investigador` **em paralelo**, com os modelos `arena-1`, `arena-2` e `arena-3`. Eles não editam código.

Todos recebem o mesmo dossiê (problema, causa raiz com evidência, restrição herdada, caso de verificação) e uma direção diferente. Nenhum vê a proposta dos outros.

1. **Mínima:** a menor mudança que resolve a causa.
2. **Estrutural:** corrige o desenho que permitiu o erro.
3. **Alternativa:** um caminho diferente dos anteriores (dados, configuração, outra camada).

Cada um devolve: ideia, arquivos e mudanças principais, como atende a restrição herdada, riscos, custo.

## Julgamento

Confira no código as afirmações que decidem a escolha. Compare em uma tabela: resolve a causa, respeita a restrição, risco de regressão, tamanho, facilidade de backport.

Escolha uma base. Pode incorporar ideias das outras. Mostre a escolha e o motivo, e entregue ao `lstack-implementador` um plano fechado.
