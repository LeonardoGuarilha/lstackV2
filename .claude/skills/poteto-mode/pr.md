# PR com evidências

## Antes de publicar

Revise cada evidência. Remova dado de cliente ou de pessoa, senha, token, IP e nome de servidor. Na dúvida, não publique e pergunte.

## Corpo do PR

Tire as seções que não se aplicam ao playbook. Em refatoração e performance, "Causa raiz" vira o motivo da mudança ou o gargalo medido.

- **Problema:** sintoma e versão do cliente.
- **Causa raiz:** com `arquivo:linha`.
- **Por que era assim:** PR ou commit de origem e a restrição que foi mantida.
- **Solução:** a proposta escolhida e por que as outras ficaram de fora.
- **Tasks:** tabela com feature, task, commit e validação, na ordem dos commits. Só se houve quebra. Use os SHAs que estão na branch.
- **Como reproduzir:** os passos do caso.
- **Evidências:** tabela antes e depois, com o SHA de cada execução.
- **Teste de regressão:** nome do teste, com a saída falhando antes e passando depois. Sem teste, o motivo.
- **Riscos e o que não foi testado.**

## Anexos

Texto e logs curtos vão no corpo, em blocos `<details>`.

`gh` e `az` não sobem imagem para o corpo do PR. Coloque as capturas já revisadas em `docs/evidencias/<id>/` na branch do PR, pela worktree da implementação, e referencie por link para o arquivo no commit. Se o time não quiser binário no repositório, deixe os arquivos em `.lstack/<id>/evidencias/` e peça ao usuário para arrastá-los no PR.

Depois de um commit só de evidência, o código não pode ter mudado em relação ao SHA verificado. Confira com `git diff`.
