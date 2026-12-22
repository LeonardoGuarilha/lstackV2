# Performance

**Linha de base:** um número medido na versão do cliente, com volume e carga parecidos com os dele. O caso dá FAIL contra a meta.
**Prova:** a meta é atingida na mesma medição, com o mesmo resultado funcional.

1. **Enquadrar:** qual operação, qual volume, quanto demora ou consome hoje e qual é a meta. Se o usuário não tiver meta, proponha uma e confirme.
2. **Caso de medição:** skill `creator-verification-skill`. Defina métrica, massa, ambiente, aquecimento e número de repetições. Inclua a conferência do resultado funcional. O caso também precisa:
   - **contar erros:** falha, timeout e retry distorcem o tempo. Medição com erro não vale.
   - **provar que o trabalho aconteceu** dentro do trecho medido: linhas gravadas, bytes lidos, requisição que chegou. Consulta que ninguém enumera e resultado vindo de cache dão número bom sem trabalho.
   - **rodar como em produção:** build Release, mesma configuração e cache no estado que o cliente encontra.
3. **Linha de base:** agente `lstack-verificador` mede. Registre mediana, pior caso e variação. Se não ficar lento aqui, compare volume, plano de execução e ambiente com os do cliente; persistindo, use a skill `diagnose`.
4. **Achar o gargalo:** skill `how`, partindo de medição e não de leitura: profiler, plano de execução, contagem de consultas, tempo por etapa. Diga quanto do tempo total o gargalo representa.
5. **Entender a decisão:** skill `why` no trecho do gargalo.
6. **Parada 1:** mostre os números, o gargalo com evidência e o ganho esperado. Peça aprovação para seguir.
7. **Soluções:** skill `arena`. Prefira, nesta ordem: não fazer o trabalho, fazer uma vez só, fazer menos, fazer depois, fazer mais barato. Cache e paralelismo trazem risco próprio: só entram com o motivo escrito.
8. Siga a **Entrega**. Uma otimização por vez, medida antes da próxima. Na verificação, alterne as versões (antes, depois, antes, depois), com pelo menos 5 execuções de cada, para que aquecimento e carga da máquina não favoreçam um lado. A que não melhorar além da variação é revertida.

No PR, mostre antes, depois, variação, número de execuções, o que limita o tempo agora e as condições da medição. Ganho maior que a fatia que o gargalo ocupava indica erro de medição: explique antes de publicar.
