---
name: why
description: Descobre por que uma lógica existe, consultando o commit, o PR e o ticket que a introduziram. Use antes de mudar uma regra existente ou em "por que isso é assim". Não altera código.
argument-hint: "<arquivo:linha, função ou regra>"
---

# Why

Alvo: $ARGUMENTS

Delegue ao agente `lstack-investigador` (papel `investigador`).

## Passos

1. `git log -L` ou `git blame -w -C` no trecho; `git log -S'<expressão>'` para achar quando entrou. Passe por cima de commits de formatação e de movimentação de arquivo.
2. Ache o PR do commit (`gh pr list --search <sha> --state merged`, `gh pr view <n> --comments`, ou o equivalente em `az repos pr`). Leia descrição, comentários e tickets ligados.
3. Procure testes, comentários e nomes que registrem a intenção.
4. Verifique se essa mudança introduziu o bug atual e desde qual versão (`git tag --contains <sha>`).

## Saída

- Commit, PR, autor e data.
- Problema que a lógica resolvia.
- **Restrição herdada:** o que a correção não pode quebrar, escrito como um cenário testável.
- Versão em que entrou.
- Confiança: **documentado** (o PR ou ticket diz) ou **inferido** (dedução). Se não houver registro, diga isso. Não invente motivo.
