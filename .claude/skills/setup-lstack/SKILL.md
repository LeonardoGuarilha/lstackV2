---
name: setup-lstack
description: Configura o LStack. Escolhe o modelo e o esforço de cada papel e registra como o projeto builda, sobe e libera versões.
disable-model-invocation: true
---

# Setup do LStack

No Codex, leia antes [codex.md](../poteto-mode/codex.md).

## 1. Modelos

| papel | usado por | Claude | esforço | Codex | esforço |
| --- | --- | --- | --- | --- | --- |
| discovery | discovery | opus | medium | gpt-6.2-sol | medium |
| investigador | how, why, diagnose | opus | high | gpt-6.2-sol | high |
| arena-1 | arena | opus | high | gpt-6.2-sol | high |
| arena-2 | arena | fable | high | gpt-6.3-astra | medium |
| arena-3 | arena | sonnet | high | gpt-6.1-terra | high |
| implementador | poteto-mode | opus | high | gpt-6.2-sol | high |
| verificador | verificação | sonnet | high | gpt-6.2-sol | medium |
| revisor-coerencia | interrogate | opus | high | gpt-6.2-sol | high |
| revisor-quebra | interrogate, blast-radius | fable | high | gpt-6.3-astra | medium |

A tabela é o preset **Equilibrado**. Pergunte primeiro se o usuário usa Claude, Codex ou os dois, e faça as perguntas abaixo para cada ferramenta usada. Pergunte com `AskUserQuestion`:

1. Preset:
   - **Equilibrado.**
   - **Econômico:** esforço medium. No Claude, sonnet em todos os papéis e haiku em arena-3. No Codex, gpt-6.2-sol em todos e gpt-6-luna em arena-3.
   - **Máximo:** mesmos modelos do Equilibrado, esforço xhigh. No Codex, os esforços disponíveis do gpt-6.3-astra dependem do plano.
2. Qual modelo e qual esforço usar no `discovery`. Essa escolha vale acima do preset.
   - **Claude:** `opus`, `sonnet`, `haiku` ou `fable`; `low`, `medium`, `high`, `xhigh` ou `max`.
   - **Codex:** os modelos que o `/model` mostra na conta; `low`, `medium`, `high`, `xhigh`, `max` ou `ultra`, conforme o modelo.
3. Se quer trocar algum outro papel, qual e para qual modelo ou esforço.

Grave a tabela completa em `.claude/lstack/models.md`, que serve às duas ferramentas. Se o arquivo já existir, altere só as colunas da ferramenta configurada. As colunas da que não foi configurada ficam com o Equilibrado. Avise que o coordenador é a própria sessão: o modelo dele se troca com `/model`.

## 2. Projeto

Descubra lendo o repositório e pergunte apenas o que não der para descobrir:

- como buildar, subir e testar a aplicação
- banco e massa de dados: como restaurar e popular
- como a aplicação é operada: web, API, desktop, serviço
- branches de destino e padrão das tags de versão
- onde implementar: `worktree` (padrão, em `.lstack/<id>/worktree`) ou `checkout atual`, para solução pesada de restaurar ou presa a um caminho fixo, como site no IIS. No Windows, se o caminho estourar o limite de 260 caracteres, registre um local mais curto, com uma pasta por `<id>`. Fora de `.lstack/`, o `uninstall.sh --purge` não remove a worktree
- arquivos locais fora do git que o build ou os testes exigem (por exemplo, `appsettings.Development.json`, `.env`), para copiar para a worktree, e o comando que restaura os pacotes
- onde ficam PRs (GitHub com `gh`, Azure DevOps com `az`) e tickets

Grave em `.claude/lstack/project.md`. Nunca grave senha: registre o nome da variável ou do arquivo onde ela está. Adicione `.lstack/` ao `.gitignore`.

## 3. Fim

Mostre o resumo. Se não existir `.claude/skills/verify-*`, sugira `/creator-verification-skill` antes do primeiro ticket.
