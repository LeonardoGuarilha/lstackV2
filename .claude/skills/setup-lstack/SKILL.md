---
name: setup-lstack
description: Configura o LStack. Escolhe o modelo e o esforço de cada papel e registra como o projeto builda, sobe e libera versões.
disable-model-invocation: true
---

# Setup do LStack

## 1. Modelos

| papel | usado por | modelo | esforço |
| --- | --- | --- | --- |
| discovery | discovery | opus | medium |
| investigador | how, why | opus | high |
| arena-1 | arena | opus | high |
| arena-2 | arena | fable | high |
| arena-3 | arena | sonnet | high |
| implementador | poteto-mode | opus | high |
| verificador | verificação | sonnet | high |
| revisor-coerencia | interrogate | opus | high |
| revisor-quebra | interrogate, blast-radius | fable | high |

A tabela é o preset **Equilibrado**. Pergunte com `AskUserQuestion`:

1. Preset: **Equilibrado**, **Econômico** (sonnet em todos os papéis, haiku em arena-3, esforço medium) ou **Máximo** (mesmos modelos do Equilibrado, esforço xhigh).
2. Qual modelo (`opus`, `sonnet`, `haiku`, `fable`) e qual esforço (`low`, `medium`, `high`, `xhigh`, `max`) usar no `discovery`. Essa escolha vale acima do preset.
3. Se quer trocar algum outro papel, qual e para qual modelo ou esforço.

Grave a tabela completa em `.claude/lstack/models.md`. Avise que o coordenador é a própria sessão: o modelo dele se troca com `/model`.

## 2. Projeto

Descubra lendo o repositório e pergunte apenas o que não der para descobrir:

- como buildar, subir e testar a aplicação
- banco e massa de dados: como restaurar e popular
- como a aplicação é operada: web, API, desktop, serviço
- branches de destino e padrão das tags de versão
- onde ficam PRs (GitHub com `gh`, Azure DevOps com `az`) e tickets

Grave em `.claude/lstack/project.md`. Nunca grave senha: registre o nome da variável ou do arquivo onde ela está. Adicione `.lstack/` ao `.gitignore`.

## 3. Fim

Mostre o resumo. Se não existir `.claude/skills/verify-*`, sugira `/creator-verification-skill` antes do primeiro ticket.
