---
name: diagnose
description: Diagnóstico diferencial de um problema de causa desconhecida que pode estar fora do código (lógica, dado de entrada como DicomTag, banco, rede, antivírus, firewall, infra, configuração ou versão). Use em "não funciona no cliente", "só acontece em um cliente", "o que pode estar causando", "pode ser ambiente" ou quando um bug não reproduz. Não corrige nada.
argument-hint: "<problema relatado> | continuar <id>"
---

# Diagnose

No Codex, leia antes [codex.md](../poteto-mode/codex.md).

Problema: $ARGUMENTS

Não chute e não pare na primeira hipótese plausível. Trate o problema como um **diagnóstico diferencial**: toda causa possível entra na lista, cada uma é confrontada com os fatos, e o que sobra vem ranqueado, com a checagem mais barata que separa uma da outra.

A entrega é uma análise, não uma correção.

Rode na sessão principal, do começo ao relatório, sem parar. Só pergunte antes se não souber nem qual rotina analisar. Modelos em `.claude/lstack/models.md`: caçadores usam o papel `investigador`. Tudo vai para `.lstack/<id>/` (`estado.md` e `diagnostico.md`), atualizado a cada passo.

## 1. Fatos do relato

Separe **fato** (observado) de **interpretação** ("o sistema perdeu o exame" é interpretação; "o estudo não aparece na lista após o envio pela modalidade" é fato). Preencha e marque o resto como `desconhecido`:

| pergunta | por que importa |
| --- | --- |
| O que exatamente acontece? Mensagem, código, print? | é a assinatura do sintoma |
| O que deveria acontecer? | é o critério de "resolvido" |
| Onde: qual cliente, servidor ou estação, módulo? | um cliente só aponta para ambiente, dado ou configuração |
| Com o quê: todos os casos ou alguns? Qual modalidade, equipamento, fabricante? | só alguns aponta para dado ou integração |
| Quando: sempre, intermitente, em certo horário, sob carga? | intermitente aponta para rede, antivírus, concorrência ou recurso |
| Desde quando? O que mudou perto disso? | começo datado aponta para mudança |
| Versão do sistema no cliente e de cada componente | regressão ou componentes misturados |
| Funciona em outro cliente na mesma versão? E em outra estação? | separa código de ambiente |
| Logs, arquivos que falham e que funcionam, dumps, prints | evidência direta |

Fatos desconhecidos viram checagens no passo 6.

Arquivos e logs do cliente podem ter dado de paciente ou pessoal. Trabalhe com eles só localmente, em `.lstack/<id>/` (no `.gitignore`), anonimize antes de citar e nunca faça commit deles.

## 2. Mapa da rotina com dependências

Use a skill `how`: "trace a rotina <rotina> de ponta a ponta, do gatilho (ação do usuário, associação DICOM, job agendado, arquivo numa pasta) até o efeito final", no código da **versão do cliente**. Acrescente ao pedido:

> Para cada passo, liste as **dependências externas**: arquivos e pastas (quem escreve, quem lê, locks, rename), rede (host, porta, protocolo, direção, timeout), banco (tabelas, procedures, transação, isolamento, timeout), configuração (chave, arquivo, valor padrão), dado de entrada (quais campos ou DicomTags são lidos e o que acontece se estiverem ausentes, vazios, longos ou com outro formato ou charset), bibliotecas de terceiros, recursos do SO (conta de serviço, permissões, memória, 32 ou 64 bits, cultura e fuso) e concorrência.
> Liste também os **pontos de falha silenciosa** (catch que engole, retorno nulo ignorado, retry sem log, fallback, valor padrão) e **o que fica no log** quando o passo falha.

Saída: diagrama mermaid e tabela passo × dependências × pontos de falha × assinatura no log. Toda hipótese aponta para um passo desse mapa.

Se houver log do cliente, ache o último passo com rastro de sucesso e o primeiro sem. O defeito está entre os dois.

## 3. Caçar hipóteses por camada

Grave fatos e mapa em `.lstack/<id>/`. Lance em paralelo um `lstack-investigador` por camada:

1. **Código e lógica:** erro de lógica, tratamento de erro, concorrência, caminho por versão. Nos trechos suspeitos, siga também a skill `why` (mudança recente, correção antiga com efeito colateral).
2. **Dado de entrada:** DicomTags e campos que a rotina lê. Com um arquivo de exemplo, despeje as tags (`dcmdump` ou a biblioteca DICOM do projeto) e compare com um que funciona.
3. **Banco de dados:** consultas, locks, timeouts, índices, collation, truncamento, versão do schema.
4. **Ambiente e infra:** rede, antivírus e EDR, firewall, SO, permissões, recursos.
5. **Configuração e versão:** diferenças para uma instalação que funciona, componentes misturados, flags, integrações (RIS, HL7, PACS externos, equipamentos).

Se o problema for claramente restrito, junte as camadas em 2 ou 3 caçadores e diga o que juntou.

Pedido comum. Troque cada `<caminho>` pelo caminho absoluto; o catálogo é [references/causes-catalog.md](references/causes-catalog.md) e a skill `why`, para a camada de código, é [../why/SKILL.md](../why/SKILL.md), ambos a partir da pasta desta skill:

> Fatos: `<caminho>`. Mapa: `<caminho>`. Catálogo: `<caminho>`. Sua camada: `<camada>`. Código: `<caminho>` (versão `<versão>`).
> Liste toda hipótese plausível da sua camada que produziria **exatamente** este sintoma. Para cada uma: mecanismo (do gatilho ao sintoma), passo do mapa, âncora `arquivo:linha`, fatos que explica e que contradiz, **assinatura** (o que mais seria verdade se fosse a causa) e **checagem discriminante** (a observação mais barata que confirma ou derruba, onde rodar, comando exato).
> Marque cada afirmação como `lido no código`, `testado localmente` ou `inferido`. Não descarte nada por parecer improvável.

## 4. Diferencial

Junte e unifique as hipóteses. Confronte cada uma com **cada fato**: ✓ explica, ✗ contradiz, ? não diz nada.

- ✗ em fato confiável: **descartada**, com o motivo. Se o fato é duvidoso (relato de terceiro, sem print), fica **rebaixada** e o fato vira algo a confirmar.

Ranqueie por ajuste aos fatos, probabilidade (o catálogo diz o que é comum) e custo de checar. Às vezes uma checagem barata derruba metade da lista.

| # | hipótese | camada | passo | mecanismo | fatos ✓/✗/? | probabilidade e motivo | checagem | custo | status |

`status`: aberta, descartada (motivo), confirmada (evidência) ou testada localmente (resultado).

## 5. Testar o que dá para testar aqui

Antes de pedir coleta ao cliente, esgote o que roda localmente. Para executar a aplicação, use o `lstack-verificador` e a skill `verify-<app>` se existir.

- **Dado:** rode a rotina com o arquivo que falha e com o que funciona. Para isolar o campo culpado, troque um de cada vez.
- **Código:** provoque o ponto de falha (timeout curto, arquivo travado, permissão negada, cultura `pt-BR`, string longa) e compare mensagem e log.
- **Banco:** rode as consultas com o volume do cenário.
- **Versão:** a mesma entrada na versão do cliente e na última.
- **Processo:** em travamento, CPU alta, memória crescendo ou queda, capture e leia dump ou trace conforme [references/forensics-dotnet.md](references/forensics-dotnet.md). Se o cliente já mandou um, comece por ele.

Uma hipótese só é **confirmada** quando o sintoma é reproduzido com a mesma assinatura, ou um dado do cliente prova a cadeia causal. Plausibilidade não confirma nada.

## 6. Roteiro de coleta para o cliente

Para o que só o ambiente do cliente decide, escreva `.lstack/<id>/coleta.md`:

- **Ordem:** primeiro o que mais divide a lista.
- **Cada item:** o que verificar, o comando exato e como ler o resultado ("se aparecer X, H3 confirmada; se não, caem H3 e H5").
- **Somente leitura.** Nada que altere configuração, reinicie serviço, apague arquivo ou desligue antivírus. Se um teste exigir mudança, separe e marque **"mudança no cliente, requer aprovação"**, com o passo para desfazer.
- Quando ajudar, um `coleta.ps1` que só lê e gera um zip. Base em [references/collect-windows.md](references/collect-windows.md).
- **Dump e trace de processo** ficam fora do `coleta.ps1`: pausam a aplicação e carregam dado sensível. Siga [references/forensics-dotnet.md](references/forensics-dotnet.md) e marque **"impacto no cliente, requer aprovação"**.

## 7. Relatório

Grave `.lstack/<id>/diagnostico.md` e responda com:

1. **Resumo:** sintoma, causas mais prováveis, próxima ação.
2. **A rotina:** diagrama e tabela, com o ponto onde o sintoma se posiciona.
3. **Causas prováveis:** ranqueadas, com mecanismo, motivo, âncora, assinatura e como confirmar.
4. **Descartadas:** cada uma com o fato que a derrubou.
5. **Testado localmente:** o que rodou e o resultado.
6. **Próximos passos:** o roteiro de coleta e o que cada resultado decide.
7. **Fragilidades:** falhas silenciosas e logs ausentes que dificultaram o diagnóstico, com o log barato que teria mostrado a causa.

Rotule cada afirmação: `reproduzido`, `testado localmente`, `lido no código`, `citado do registro`, `relatado` ou `inferido`. Termine com: `/clear` e depois `/diagnose continuar <id>` com o resultado da coleta.

## Rodadas seguintes

Com `continuar <id>`, leia `estado.md` e `diagnostico.md`, acrescente os fatos novos e refaça o passo 4 só com eles. Não recomece.

- **Causa no código:** sugira o playbook de bug do `/poteto-mode`, sem iniciar. O mapa, o mecanismo e a checagem que confirmou adiantam a investigação e o caso de reprodução.
- **Ambiente ou configuração:** entregue a correção operacional (o que mudar, como validar, como desfazer). Se o sistema deveria ter avisado, proponha a melhoria do item 7.
- **Dado** (fora do padrão, vindo de equipamento): diga se viola a norma (cite a seção se tiver certeza) ou se é válido e o sistema deveria aceitar. No segundo caso é bug.
