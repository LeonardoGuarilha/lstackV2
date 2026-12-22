# Refatoração

A estrutura muda, o comportamento não.

**Linha de base:** PASS no comportamento atual.
**Prova:** o mesmo caso dá PASS, com as mesmas saídas.

1. **Enquadrar:** o que está difícil hoje e como fica melhor depois. Sem ganho concreto, diga que não vale a pena e pare.
2. **Mapear:** skill `how`. Liste entradas, saídas, efeitos no banco e todos os chamadores, inclusive por reflexão, configuração, texto e SQL.
3. **Entender a decisão:** skill `why` no que parece estranho ou sobrando. Pode ser uma restrição herdada.
4. **Caso de equivalência:** skill `creator-verification-skill`. O caso registra o comportamento atual, esquisitices incluídas. Onde faltar teste automatizado, planeje um que fixe o comportamento, em commit anterior à mudança.
5. **Linha de base:** agente `lstack-verificador` roda o caso no código atual e guarda as saídas para comparar.
6. **Soluções:** skill `arena`, só se houver mais de um desenho razoável. O plano só vai ao implementador depois da Parada 1.
7. **Impacto:** skill `blast-radius` sobre o plano escolhido. Dispense, com o motivo, se a mudança fica dentro de um método ou classe privada.
8. **Parada 1:** mostre a estrutura atual, a proposta, o ganho, o comportamento fixado, o fato que torna a mudança segura (provado ou não) e os passos. Peça aprovação para seguir.
9. Siga a **Entrega**. Peça ao implementador passos pequenos, um commit por passo, com build e testes passando em cada um. O teste que fixa o comportamento não pode ser alterado para passar.

Achou um bug no caminho? Não corrija junto. Registre e proponha um pedido separado.
