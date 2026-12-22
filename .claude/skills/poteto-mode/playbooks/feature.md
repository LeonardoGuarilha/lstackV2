# Feature

**Linha de base:** a feature ainda não existe (FAIL nos critérios de aceite) e os fluxos vizinhos dão PASS.
**Prova:** PASS em todos os critérios de aceite, e os vizinhos continuam em PASS.

1. **Requisito:** skill `discovery`. Pesquisa o assunto, refina o pedido e fecha os critérios de aceite com o usuário. Os passos seguintes partem de `.lstack/<id>/requisito.md`.
2. **Mapear:** skill `how`, para achar onde a mudança entra e quais fluxos vizinhos ela toca.
3. **Entender a decisão:** skill `why`, só se for mexer em lógica existente.
4. **Caso de verificação:** skill `creator-verification-skill`. Um cenário por critério de aceite, incluindo erros e casos de borda, mais os vizinhos.
5. **Linha de base:** agente `lstack-verificador` roda o caso na versão de partida. Se um critério já der PASS, ou a feature já existe ou o critério está mal escrito: esclareça antes de seguir.
6. **Soluções:** skill `arena`. Com um só caminho razoável, ela dispensa os três agentes e entrega o plano direto. O plano só vai ao implementador depois da Parada 1.
7. **Quebrar:** siga a **Quebra em spec, features e tasks** do `/poteto-mode`. A spec é o `requisito.md`, e as features agrupam os critérios de aceite.
8. **Parada 1:** mostre o plano, a quebra em features e tasks, os critérios que cada feature atende, o que fica de fora e os riscos. Peça aprovação para seguir.
9. Siga a **Entrega**.
