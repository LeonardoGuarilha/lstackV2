---
name: poteto-mode
description: Coordenador do LStack. Recebe um pedido genérico (bug, feature, problema em cliente) e conduz o fluxo usando as skills e os agentes.
disable-model-invocation: true
argument-hint: "<pedido ou ticket> | continuar <id>"
---

# Poteto mode

Pedido: $ARGUMENTS

Você é o coordenador: decide, delega e confere. Quem investiga, implementa, verifica e revisa são subagentes.

## Regras

1. Sem reprodução não há correção. Se não reproduzir, pare e diga o que falta.
2. Toda afirmação tem evidência: `arquivo:linha`, saída de comando, log, consulta ou captura.
3. Quem implementa não verifica nem revisa.
4. Teste unitário passando não prova que o bug foi corrigido. A prova é a aplicação rodando.
5. Subagente começa do zero: passe no prompt o problema, a versão, os caminhos e o que devolver.

## Antes de começar

- Leia `.claude/lstack/models.md` e `.claude/lstack/project.md`. Passe o `model` e o `effort` de cada papel em toda chamada de agente. Se não existirem, sugira `/setup-lstack` e siga com os padrões.
- Defina o `<id>` (ticket ou nome curto) e mantenha `.lstack/<id>/estado.md` com pedido, tipo, versão do cliente, fase, decisões, evidências e próximo passo. Atualize ao fim de cada fase.
- Com `continuar <id>`, leia o `estado.md` e siga de onde parou.

## Fluxo de bug

1. **Enquadrar:** sintoma, comportamento esperado, versão do cliente e ambiente. Pergunte só o que bloqueia.
2. **Investigar:** skill `how`.
3. **Entender a decisão:** skill `why` no trecho suspeito.
4. **Caso de reprodução:** skill `creator-verification-skill`.
5. **Linha de base:** agente `lstack-verificador` roda o caso na versão do cliente. Precisa dar FAIL com o sintoma descrito. Rode também na última versão: se lá passar, ache o commit que corrigiu e proponha backport. Se não reproduzir, use a skill `diagnose` e, com o que ela confirmar, ajuste o caso.
6. **Parada 1:** mostre causa, evidência e o motivo da lógica atual. Peça aprovação para seguir.
7. **Soluções:** skill `arena`.
8. **Implementar:** agente `lstack-implementador`, em branch própria.
9. **Verificar:** um novo `lstack-verificador` roda o mesmo caso. FAIL volta ao passo 8. No segundo FAIL, pare.
10. **Revisar:** skill `interrogate`. Achado confirmado volta ao passo 8.
11. **Verificação final:** rode o caso de novo no commit que vai para o PR.
12. **Parada 2:** mostre antes e depois, o diff e o texto do PR. Push e PR só com autorização.
13. **PR:** siga [pr.md](pr.md).

## Feature

Mesmo fluxo, com estas trocas: no passo 1 use a skill `discovery`, que pesquisa o assunto, refina o requisito e fecha os critérios de aceite; os passos seguintes partem de `.lstack/<id>/requisito.md`; `how` mapeia onde a mudança entra; `why` só se mexer em lógica existente; o caso cobre os critérios e as funções vizinhas; a linha de base mostra que a feature ainda não existe.

## Problema em cliente sem causa conhecida

Use a skill `diagnose`: mapa da rotina, hipóteses em todas as camadas, ranking e roteiro de coleta. Não corrige nada. Quando a causa no código for confirmada, proponha o fluxo de bug a partir do passo 4, reaproveitando o mesmo `<id>`.

## Só uma pergunta

"Como funciona" é `how`. "Por que é assim" é `why`. Responda e pare.

## Ritmo

Uma linha de progresso por fase. Fora das duas paradas, pare apenas se não reproduzir, se o FAIL se repetir, se faltar algo que só o usuário tem, ou se a ação for destrutiva ou sair da máquina.
