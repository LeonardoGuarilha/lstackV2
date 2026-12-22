# Bug

**Linha de base:** FAIL na versão do cliente, com o sintoma descrito.
**Prova:** o mesmo caso dá PASS. Se houver teste de regressão, ele falha sem a correção e passa com ela.

1. **Enquadrar:** sintoma, comportamento esperado, versão do cliente e ambiente. Pergunte só o que bloqueia.
2. **Investigar:** skill `how`.
3. **Entender a decisão:** skill `why` no trecho suspeito.
4. **Caso de reprodução:** skill `creator-verification-skill`.
5. **Linha de base:** agente `lstack-verificador` roda o caso na versão do cliente e na última.
   - FAIL nas duas: siga.
   - FAIL no cliente e PASS na última: já foi corrigido. Ache o commit e proponha o playbook [backport](backport.md).
   - Não reproduziu: use a skill `diagnose` e, com o que ela confirmar, ajuste o caso.
6. **Parada 1:** mostre causa, evidência e o motivo da lógica atual. Peça aprovação para seguir.
7. **Teste de regressão:** decida se há um teste automatizado barato para este defeito e passe a decisão à `arena`, para entrar no plano.
   - **Há:** o projeto já testa esse trecho, ou dá para testar sem montar infraestrutura. Diga o arquivo, o cenário e o comando. O teste descreve o comportamento esperado, não a implementação.
   - **Não há:** exigiria simular quase tudo, depende de tempo ou de ambiente, ou precisa de estrutura nova. Não force: diga o motivo, que vai para o PR. O caso de reprodução continua sendo a prova.
8. **Soluções:** skill `arena`. Com um só caminho razoável, ela dispensa os três agentes e entrega o plano direto.
9. **Quebrar:** siga a **Quebra em spec, features e tasks** do `/poteto-mode`. A spec é a causa raiz registrada no `estado.md` mais o caso de reprodução. Quase sempre é uma feature só, com 1 a 3 tasks. Com teste de regressão, ele é a primeira task, com commit próprio, antes da correção. Mostre a quebra e siga, sem nova parada.
10. Siga a **Entrega**.
