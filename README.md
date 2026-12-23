# LStack

Playbook de desenvolvimento para Claude Code e Codex: investigar, reproduzir, corrigir, verificar e revisar, com evidências.

## Comandos

No Codex, troque a `/` por `$`: `$poteto-mode <pedido>`, `$how`, `$diagnose`.

| comando | o que faz |
| --- | --- |
| `/setup-lstack` | escolhe os modelos por papel e registra como o projeto roda |
| `/poteto-mode <pedido>` | escolhe o playbook e coordena o fluxo inteiro |
| `/discovery` | pesquisa o assunto e refina o requisito antes de implementar |
| `/diagnose` | problema no cliente sem causa conhecida: hipóteses em todas as camadas e roteiro de coleta |
| `/how` | como o fluxo funciona e qual é a causa raiz |
| `/why` | por que a lógica existe (commit, PR, ticket) |
| `/creator-verification-skill` | cria o passo a passo que reproduz o problema na aplicação |
| `/arena` | três soluções diferentes e a escolha da melhor |
| `/blast-radius` | o que a mudança pode quebrar fora do diff, com prova executada |
| `/interrogate` | dois revisores independentes |

## Playbooks

O `/poteto-mode` escolhe um conforme o pedido. Muda o que se mede antes e o que prova o resultado; da implementação ao PR, os passos são os mesmos.

| playbook | antes da mudança | prova |
| --- | --- | --- |
| [bug](.claude/skills/poteto-mode/playbooks/bug.md) | falha com o sintoma | o mesmo caso passa, com teste de regressão quando for barato |
| [feature](.claude/skills/poteto-mode/playbooks/feature.md) | ainda não existe | critérios de aceite passam |
| [refatoração](.claude/skills/poteto-mode/playbooks/refatoracao.md) | passa | continua passando, com as mesmas saídas |
| [performance](.claude/skills/poteto-mode/playbooks/performance.md) | número medido, fora da meta | meta atingida na mesma medição |
| [backport](.claude/skills/poteto-mode/playbooks/backport.md) | falha no cliente, passa na versão corrigida | passa na versão do cliente |

## Specs, features e tasks

Em bug e feature, o plano é quebrado antes de implementar. Cada task gera um commit, e a validação cresce com o nível:

| nível | validação |
| --- | --- |
| task | build, testes, critério de pronto e escopo do diff |
| feature | cenários dela na aplicação rodando |
| spec | caso completo com vizinhos, `interrogate`, verificação final e a sua autorização |

O andamento fica em `.lstack/<id>/tasks.md`, e `/poteto-mode continuar <id>` retoma da task certa. Bug pequeno costuma ter uma feature e 1 a 3 tasks.

## Fluxo de bug e feature

Em feature, a aprovação vem depois da quebra, já com o plano e as tasks.

```mermaid
flowchart TD
    A[pedido] -->|causa desconhecida no cliente| X[diagnose]
    X -->|coleta no cliente| X
    X -->|causa no código| D
    A -->|feature| Y[discovery] --> B
    A -->|bug| B[how] --> C[why] --> D[caso de reprodução]
    D --> E{reproduz?}
    E -->|não| X
    E -->|sim| P1([você aprova]) --> F[arena] --> Q[quebra em features e tasks]
    Q --> G[implementa a task] --> T{build, testes e critério}
    T -->|falha| G
    T -->|ok, um commit| M{última da feature?}
    M -->|não, próxima task| G
    M -->|sim| H{verifica na aplicação}
    H -->|FAIL, task de correção| G
    H -->|PASS, próxima feature| G
    H -->|PASS em todas| I[interrogate]
    I -->|achado, task de correção| G
    I --> J[verificação final] --> P2([você autoriza]) --> K[PR com evidências]
```

## Instalar

Nesta pasta os comandos já funcionam. Para usar em outros projetos, clone o LStack e rode o instalador. É o mesmo comando no macOS, no Linux e no Windows (no **Git Bash**, que vem com o Git):

| comando | instala |
| --- | --- |
| `./install-local.sh` | Claude Code, em todos os seus projetos |
| `./install-local.sh --codex` | Codex, em todos os seus projetos |
| `./install-local.sh --project <repo>` | Claude Code, só no projeto, para versionar com o time |
| `./install-local.sh --codex --project <repo>` | Codex, só no projeto |

Para usar as duas ferramentas, rode com e sem `--codex`.

Flags, que podem ser combinadas:

| flag | o que faz |
| --- | --- |
| (nenhuma) | Claude Code, no usuário: symlinks em `~/.claude/skills` e `~/.claude/agents` |
| `--codex` | troca o alvo para o Codex: `.agents/skills` e agentes TOML em `.codex/agents` |
| `--project <repo>` | instala no projeto, como cópia, em vez de no usuário |
| `--remove` | desfaz a instalação do alvo escolhido pelas outras flags |
| `-h`, `--help` | mostra a ajuda |

Exemplo, do clone ao uso em um projeto com as duas ferramentas:

```bash
git clone https://github.com/LeonardoGuarilha/lstackV2.git
cd lstackV2
./install-local.sh --project /caminho/do/projeto           # Claude Code
./install-local.sh --codex --project /caminho/do/projeto   # Codex
```

Para atualizar, rode `git pull` e os mesmos comandos. Para remover:

```bash
./install-local.sh --remove                                         # Claude Code, no usuário
./install-local.sh --codex --project /caminho/do/projeto --remove   # Codex, no projeto
```

Para desinstalar tudo, das duas ferramentas de uma vez, use o `uninstall.sh`. Sem `--yes`, ele só mostra o que seria removido:

```bash
./uninstall.sh --project /caminho/do/projeto                 # mostra
./uninstall.sh --project /caminho/do/projeto --yes           # remove
./uninstall.sh --project /caminho/do/projeto --purge --yes   # remove também o que o LStack gerou
```

| flag | o que faz |
| --- | --- |
| (nenhuma) | mostra o que sairia da instalação de usuário |
| `--project <repo>` | inclui o projeto, além do usuário; pode repetir |
| `--purge` | inclui o que foi gerado no projeto: `.claude/lstack/`, skills `verify-<app>`, `.lstack/` e os worktrees dentro dela. **O que não está no git se perde** |
| `--yes` | remove de verdade |
| `-h`, `--help` | mostra a ajuda |

Para rodar a partir do PowerShell:

```powershell
& "C:\Program Files\Git\bin\bash.exe" ./install-local.sh --project "C:\caminho\do\projeto"
```

- **Atualizar:** a instalação de usuário usa symlinks, então `git pull` no clone atualiza as skills. Rode o instalador de novo se entrar skill ou agente novo, e sempre no Codex (os agentes são gerados) e nos projetos (são cópias).
- **Windows sem Modo de Desenvolvedor:** o symlink não é permitido e o instalador copia. Rode de novo depois de cada `git pull`.
- **Skill com o mesmo nome:** se você já tem uma `how` ou `why` sua, por exemplo, o instalador para sem alterar nada.
- **Cópias:** o que você editar nas skills do LStack dentro de um projeto é substituído na próxima instalação.
- **Codex com `config.toml` próprio:** o instalador não mexe nele e mostra as linhas que faltam.

Depois, em cada projeto (no Codex, com `$`):

```text
/setup-lstack
/creator-verification-skill
```

## Claude Code e Codex

As skills são as mesmas, e um ticket começado em uma ferramenta pode continuar na outra com `continuar <id>`.

| | Claude Code | Codex |
| --- | --- | --- |
| skills | `.claude/skills` | `.agents/skills` |
| agentes | `.claude/agents/*.md` | `.codex/agents/*.toml`, gerados a partir do `.md` |
| modelos por papel | `.claude/lstack/models.md` | o mesmo arquivo, em colunas próprias |
| adaptações | | [codex.md](.claude/skills/poteto-mode/codex.md) |

Diferenças no Codex:

- Marque o projeto como confiável ao abrir. Sem isso ele ignora o `.codex/` do projeto, e os agentes instalados nele não aparecem.
- `git commit` e `git worktree` pedem aprovação, porque o sandbox protege `.git`.
- Os agentes que só leem seguem essa regra por instrução. No Claude Code, as ferramentas de edição são bloqueadas.

## Exemplos

No Codex, os mesmos pedidos com `$`: `$poteto-mode continuar BUG-123`.

```text
/poteto-mode BUG-123: cliente na 4.2 diz que o total sai errado em pedidos com mais de 500 itens
/poteto-mode FEAT-45: exportar o relatório em CSV respeitando o filtro
/poteto-mode só no cliente X a integração dá timeout; nas outras unidades funciona
/poteto-mode levar a correção do BUG-98 para a 4.2
/poteto-mode a listagem de pedidos leva 40s com 200 mil registros; precisa ficar abaixo de 3s
/poteto-mode separar o cálculo de imposto da tela de pedido, sem mudar o resultado
/poteto-mode continuar BUG-123
/diagnose no cliente Y a busca funciona, mas a recuperação falha; log em ./logs/y.zip
/diagnose o serviço trava uma vez por dia no cliente Z; dump em ./dumps/z.dmp
/blast-radius levar o commit abc123 para a 4.2
/why por que o pedido é recarregado depois de salvar?
```
