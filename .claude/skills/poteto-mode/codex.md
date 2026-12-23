# LStack no Codex

As skills são as mesmas do Claude Code e foram escritas com os termos dele. No Codex, leia assim:

| na skill | no Codex |
| --- | --- |
| `$ARGUMENTS` | não é substituído: use o texto que o usuário escreveu junto do nome da skill |
| `/how`, `/poteto-mode` e as outras skills | `$how`, `$poteto-mode`. Nas mensagens ao usuário, escreva com `$` |
| skill `x`, citada em um passo | leia `../x/SKILL.md`, a partir da pasta deste arquivo, e siga, na sessão principal |
| agente `lstack-x` | `spawn_agent` com `agent_type: "lstack-x"` |
| `model` e `effort` do papel | `model` e `reasoning_effort`, das colunas Codex de `.claude/lstack/models.md` |
| `AskUserQuestion` | a ferramenta de perguntas ao usuário. Se ela não estiver disponível, pergunte em texto, com opções numeradas, e encerre o turno |
| `/clear` | `/new` |

## Subagentes

As skills do LStack pedem delegação de forma explícita: lance os subagentes sem esperar que o usuário peça.

- Passe sempre `agent_type`, `model` e `reasoning_effort`. A ferramenta sugere omiti-los, mas usar o LStack é o pedido explícito do usuário para defini-los.
- Passe sempre `fork_turns: "none"`. O padrão entrega a conversa inteira ao subagente, o que acaba com a independência do revisor e do verificador, e não aceita trocar modelo nem esforço.
- Como ele começa do zero, o prompt leva tudo: problema, versão, caminhos e o que devolver.
- Sem `models.md`, ou sem as colunas Codex nele, use a tabela de [setup-lstack](../setup-lstack/SKILL.md) e sugira `$setup-lstack`. Se a conta não tiver o modelo ou o esforço, use o da sessão e avise.
- Se faltar vaga para rodar todos em paralelo, lance o restante conforme os primeiros terminarem. Não junte papéis nem reduza a quantidade.
- Se o `agent_type` não existir, faltam os agentes em `.codex/agents` (do projeto ou do usuário) ou o projeto não está marcado como confiável. Avise e pare: não faça você o papel do subagente.

## Sandbox

- `git commit`, `git switch -c` e `git worktree` escrevem em `.git`, que é protegido. Peça aprovação para rodar o comando fora do sandbox. O mesmo vale para rede: `gh`, `az`, restaurar pacotes.
- Se o `project.md` puser a worktree da implementação fora do projeto, gravar nela também pede aprovação. No padrão, `.lstack/<id>/worktree`, só o git pede.
- Essa aprovação é do comando. Ela não substitui a Parada 1 nem a Parada 2.
- O que o LStack gera no projeto (`lstack/`, `skills/verify-<app>`) vai sempre em `.claude/`, porque `.agents` e `.codex` são protegidos. O Codex pode não listar a `verify-<app>`: leia-a pelo caminho.
- O Codex não restringe ferramentas por agente. Depois de um investigador, revisor ou verificador, confira com `git status` que o projeto não mudou.
