# LStack

Playbook de desenvolvimento para Claude Code: investigar, reproduzir, corrigir, verificar e revisar, com evidências.

## Comandos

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

Nesta pasta os comandos já funcionam. Para usar em um projeto:

```bash
mkdir -p /caminho/do/projeto/.claude
cp -R .claude/skills .claude/agents /caminho/do/projeto/.claude/
```

Depois, no projeto:

```text
/setup-lstack
/creator-verification-skill
```

## Exemplos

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
