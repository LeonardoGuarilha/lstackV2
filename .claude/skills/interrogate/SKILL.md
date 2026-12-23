---
name: interrogate
description: Dois revisores independentes, em contexto limpo, revisam a mudança com focos diferentes. Use depois de implementar e verificar.
argument-hint: "[branch, PR ou diff]"
---

# Interrogate

No Codex, leia antes `.claude/skills/poteto-mode/codex.md`.

Alvo: $ARGUMENTS (vazio: diff da branch atual contra a branch de destino)

Rode na sessão principal. Lance dois agentes `lstack-revisor` **em paralelo**. Passe a cada um o problema original, o diff e o caso de verificação. **Não** passe o raciocínio do implementador nem o seu.

- **revisor-coerencia:** a mudança resolve o problema que foi relatado? Trata a causa ou o sintoma? Falta algum cenário? Há código fora do escopo?
- **revisor-quebra:** o que quebra? Regressão, restrição herdada, chamadores, concorrência, dados antigos, volume, nulos, erros.

## Prova

Peça a cada revisor que prove o achado executando: teste que falha, script de reprodução ou comando que mostre o resultado errado. O achado traz o comando exato (e o conteúdo do teste ou script, se criou um), a saída obtida e a saída esperada. O que não foi executado volta marcado como **não provado**.

Cada revisor trabalha em um `git worktree` próprio e temporário, no commit revisado, e o remove no fim. Se houver mudança sem commit no alvo, leve-a para o worktree. Nunca use banco ou ambiente de produção.

## Consolidação

Para cada achado, rode você mesmo o comando, em um worktree seu. Classifique:

- **corrigir:** a sua execução mostrou a falha e ela afeta o resultado. Registre comando e saída. Volta ao implementador.
- **sugestão:** melhora opcional, ou risco plausível que não deu para executar. Diga o que faltou para provar. Mostre ao usuário.
- **descartado:** não se confirma. Diga o motivo.

Depois de qualquer mudança no código, a verificação roda de novo.
