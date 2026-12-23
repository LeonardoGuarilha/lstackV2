---
name: why
description: Descobre por que uma lógica existe, consultando o commit, o PR e o ticket que a introduziram. Use antes de mudar uma regra existente ou em "por que isso é assim". Não altera código.
argument-hint: "<arquivo:linha, função ou regra>"
---

# Why

No Codex, leia antes `.claude/skills/poteto-mode/codex.md`.

Alvo: $ARGUMENTS

Delegue ao agente `lstack-investigador` (papel `investigador`).

## Passos

1. `git log -L` ou `git blame -w -C` no trecho; `git log -S'<expressão>'` para achar quando entrou. Passe por cima de commits de formatação e de movimentação de arquivo.
2. Ache o PR do commit e leia descrição, comentários e tickets ligados.
   - **GitHub:** `gh pr list --search <sha> --state merged` e `gh pr view <n> --comments`.
   - **Azure DevOps:** pegue o número na mensagem do merge (`Merged PR 123: ...`) e abra com `az repos pr show --id 123`. Os comentários não vêm nesse comando: leia as threads do PR com `az devops invoke` (área `git`, recurso `pullRequestThreads`). Se não conseguir, diga que não foram lidos.
3. Siga as mudanças posteriores no mesmo trecho, da introdução até hoje, e leia o PR de cada uma que alterou o comportamento. O motivo original pode ter mudado ou deixado de valer.
4. Procure testes, comentários e nomes que registrem a intenção. Se o PR não explicar o motivo, procure também em changelog, notas de versão, documentação e PRs próximos que tocaram o mesmo assunto.
5. Verifique se a introdução ou alguma mudança posterior causou o bug atual e desde qual versão (`git tag --contains <sha>`).

## Saída

- Commit, PR, autor e data.
- Problema que a lógica resolvia, com o trecho literal do PR, commit ou ticket que diz isso e o link ou SHA.
- Mudanças posteriores que alteraram o comportamento, com o motivo de cada uma, e se o motivo original ainda vale.
- **Restrição herdada:** o que a correção não pode quebrar, escrito como um cenário testável.
- Versão em que entrou.
- Confiança: **documentado** (o PR ou ticket diz) ou **inferido** (dedução). Se não houver registro, diga isso. Não invente motivo.
- **Sem resposta:** o que o registro não explica e onde você procurou.
