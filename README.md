# LStack

Playbook de desenvolvimento para Claude Code: investigar, reproduzir, corrigir, verificar e revisar, com evidências.

## Comandos

| comando | o que faz |
| --- | --- |
| `/setup-lstack` | escolhe os modelos por papel e registra como o projeto roda |
| `/poteto-mode <pedido>` | coordena o fluxo inteiro |
| `/discovery` | pesquisa o assunto e refina o requisito antes de implementar |
| `/diagnose` | problema no cliente sem causa conhecida: hipóteses em todas as camadas e roteiro de coleta |
| `/how` | como o fluxo funciona e qual é a causa raiz |
| `/why` | por que a lógica existe (commit, PR, ticket) |
| `/creator-verification-skill` | cria o passo a passo que reproduz o problema na aplicação |
| `/arena` | três soluções diferentes e a escolha da melhor |
| `/interrogate` | dois revisores independentes |

## Fluxo

```mermaid
flowchart TD
    A[pedido] -->|causa desconhecida no cliente| X[diagnose]
    X -->|coleta no cliente| X
    X -->|causa no código| D
    A -->|feature| Y[discovery] --> B
    A -->|bug| B[how] --> C[why] --> D[caso de reprodução]
    D --> E{reproduz?}
    E -->|não| X
    E -->|sim| P1([você aprova]) --> F[arena] --> G[implementa]
    G --> H{verifica}
    H -->|FAIL| G
    H -->|PASS| I[interrogate]
    I -->|achado| G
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
/poteto-mode continuar BUG-123
/diagnose no cliente Y a busca funciona, mas a recuperação falha; log em ./logs/y.zip
/why por que o pedido é recarregado depois de salvar?
```
