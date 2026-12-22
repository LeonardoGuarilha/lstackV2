# Backport

Levar uma correção que já existe para a versão do cliente.

**Linha de base:** FAIL na versão do cliente e PASS na versão que tem a correção.
**Prova:** o mesmo caso dá PASS na versão do cliente com a correção aplicada, e os vizinhos continuam em PASS.

1. **Enquadrar:** versão do cliente, versão corrigida e branch de destino, conforme `.claude/lstack/project.md`. Se não houver branch de manutenção para essa versão, pergunte de onde ela deve sair.
2. **Achar a correção:** skill `why` no trecho, para chegar ao commit e ao PR. Confirme que é ela que corrige: o caso dá FAIL no commit anterior e PASS nela. Se vier do playbook de bug, reaproveite o caso e as evidências.
3. **Caso:** se ainda não existir, skill `creator-verification-skill`.
4. **Linha de base:** agente `lstack-verificador` roda o caso na versão do cliente e na corrigida.
5. **Dependências:** skill `how`, comparando as duas versões. Procure commits de que a correção depende, correções posteriores no mesmo trecho, migração de banco, configuração e versão de biblioteca.
6. **Impacto:** skill `blast-radius`, com os commits que entram e a versão de destino. O que era seguro na versão de origem pode não ser nesta.
7. **Parada 1:** mostre os commits que entram, os que ficam de fora, os conflitos previstos, o fato que torna a mudança segura (provado ou não) e os riscos. Migração de banco aparece em destaque. Peça aprovação para seguir.
8. **Plano:** `git cherry-pick -x` sobre a branch de destino, só com os commits aprovados. Se a correção original tem teste de regressão, ele vai junto, antes dela. Se a correção não couber sem mudar a lógica, use a skill `arena` para adaptar.
9. Siga a **Entrega**. O PR aponta para a branch da versão do cliente, cita o PR original e lista o que mudou em relação a ele.

Não aproveite para levar melhoria junto. Se outras versões em uso têm o mesmo defeito, liste-as para o usuário decidir.
