---
name: blast-radius
description: Descobre o que uma mudança pode quebrar em outro lugar, além do diff, e prova executando o fato que a torna segura. Use antes de aprovar um backport ou uma refatoração, em "o que isso pode quebrar", "é seguro levar isso", "qual o impacto" ou para avaliar um PR pequeno em que você não confia. Não altera código.
argument-hint: "<plano, commits, branch, PR ou diff>"
---

# Blast radius

No Codex, leia antes `.claude/skills/poteto-mode/codex.md`.

Alvo: $ARGUMENTS (vazio: diff da branch atual contra a branch de destino)

O `how` diz o que o código faz e o `why`, por que ele é assim. Aqui a pergunta é o que a mudança quebra **em outro lugar**. Listar chamadores não basta: o que interessa é a quebra que a busca por texto não mostra.

Delegue a um agente `lstack-revisor` (papel `revisor-quebra` em `.claude/lstack/models.md`). Passe o problema, o alvo, a versão de destino, a restrição herdada, se houver, e as instruções abaixo. Se a mudança ainda não existe, o alvo é o plano ou a lista de commits.

## O que o revisor faz

1. **Lê a mudança:** o que entra, sai e passa a se comportar diferente, inclusive o que o diff ou o plano não diz.
2. **Acha o fato que a torna segura.** Quase sempre a segurança depende de um ou dois fatos, como "ninguém lê esta coluna depois do fechamento". Gasta o tempo aqui, não em uma lista longa de talvez.
3. **Olha onde a busca não alcança:**
   - reflexão, injeção de dependência, serialização, binding de tela e nomes em texto
   - SQL, procedures, views, triggers, relatórios e jobs que usam a mesma tabela
   - contratos com outros sistemas: JSON, XML, HL7, arquivo, e componentes instalados em outra versão
   - configuração, feature flag, ordem de execução, transação, concorrência e descarte de objetos
   - código-fonte e versão da biblioteca chamada
   - dados antigos gravados pela regra anterior
4. **Prova o fato** com um script ou teste que chama o código real e falha se o fato for falso, em um `git worktree` temporário. Nunca em banco ou ambiente de produção.

## Força da prova

Leve cada fato decisivo até o nível mais alto que for barato e diga em qual parou:

1. afirmado: não vale nada sozinho
2. apontado: `arquivo:linha` ou fonte da biblioteca
3. demonstrado: a falha foi seguida passo a passo e não chega ao ponto crítico
4. executado: script ou teste sobre o código real
5. reproduzido na aplicação rodando

Abaixo do nível 4, o fato sai como **não provado**.

## Saída

- **O que muda,** incluindo o que não é óbvio.
- **Fato que a torna segura:** nível da prova, comando exato, conteúdo do script e saída. Ou **não provado**, com o que faltou.
- **Riscos:** como quebra, `arquivo:linha`, chance, impacto e como checar.
- **Verificado e descartado:** o que foi olhado e por que não é problema. Busca sem resultado também conta; cite a busca.
- **Antes de seguir:** o teste mais barato que pega a quebra real.

Não invente chamador nem API. Sem risco relevante, diga isso.

## Depois do agente

1. Rode você mesmo a prova do fato decisivo, em um worktree seu.
2. Dentro de uma tarefa, guarde o resultado em `.lstack/<id>/blast-radius.md` e o script em `.lstack/<id>/blast-radius/`. Acrescente os riscos confirmados aos **Vizinhos** do caso de verificação.
3. Fato não provado vai para a Parada 1 em destaque. Quem decide seguir assim é o usuário.

O resultado não substitui o `interrogate`: ele avalia o que se pretende fazer, e o `interrogate` revisa o que foi feito. Não o repasse aos revisores, para não induzi-los.
