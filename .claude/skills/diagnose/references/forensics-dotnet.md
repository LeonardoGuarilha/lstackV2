# Forensics de processo .NET (Windows)

Para travamento, CPU alta, memória que cresce, queda do processo ou lentidão sem causa no log. O código sugere hipóteses; o processo mostra o que estava acontecendo. A entrega é um diagnóstico com evidência, não uma correção.

## Antes de coletar

- **Não é coleta inofensiva.** Dump completo pausa o processo e pode ocupar vários GB; `dotnet-gcdump` força uma coleta de lixo completa, que também pausa. No `coleta.md`, marque como **"impacto no cliente, requer aprovação"**, com horário combinado e espaço em disco conferido. Não coloque no `coleta.ps1` padrão.
- **Dado sensível.** O dump completo contém a memória do processo: dado de paciente, senha, token e string de conexão. Canal seguro, só em `.lstack/<id>/`, nunca em ticket ou PR. Apague quando o caso fechar.
- **Runtime.** As ferramentas `dotnet-*` coletam de .NET Core 3.1 em diante. Em .NET Framework, use ProcDump para dump e PerfView para trace.
- **Bits.** Para aplicação x86, use a versão x86 das ferramentas `dotnet-*`. O ProcDump já gera dump de 32 bits para processo de 32 bits; não use `-64`.
- **Usuário.** Rode com a mesma conta do processo ou como administrador.
- Sem SDK no cliente, leve os executáveis avulsos: `https://aka.ms/dotnet-dump/win-x64` (ou `win-x86`), e o mesmo padrão para `dotnet-trace`, `dotnet-counters` e `dotnet-gcdump`.
- Guarde junto a versão exata da aplicação e os PDBs dela.

## O que coletar

Comece pelo mais leve que decide a hipótese.

| sintoma | coleta |
| --- | --- |
| não se sabe se é CPU, memória ou threads | contadores por alguns minutos, durante o sintoma |
| travou, não responde | 2 ou 3 dumps com cerca de 10 s entre eles |
| CPU alta | 3 dumps disparados pelo limite de CPU, ou trace com CPU por thread no PerfView |
| lento, sem CPU alta | trace de 30 s durante a lentidão |
| memória cresce | 2 capturas: uma logo após o aquecimento, outra depois de crescer |
| processo cai | dump na exceção não tratada, armado antes da queda |

```text
dotnet-counters collect -p <pid> --refresh-interval 3 --format csv -o contadores.csv
dotnet-trace collect -p <pid> --duration 00:00:00:30 -o lento.nettrace
dotnet-gcdump collect -p <pid> -o heap1.gcdump
dotnet-dump collect -p <pid> --type Full -o app.dmp

procdump -accepteula -ma -s 10 -n 3 <pid> <pasta>          (travado: 3 dumps em intervalos)
procdump -accepteula -ma -h <pid> <pasta>                  (janela sem responder por 5 s)
procdump -accepteula -ma -c 80 -s 10 -n 3 <pid> <pasta>    (CPU acima de 80% por 10 s)
procdump -accepteula -ma -m 1500 <pid> <pasta>             (memória acima de 1500 MB)
procdump -accepteula -ma -e <pid> <pasta>                  (exceção não tratada)
```

- `-c` é percentual da máquina inteira. Uma thread em laço em 8 núcleos dá cerca de 12%: use `-u` para medir em relação a um núcleo.
- `--duration` é `dd:hh:mm:ss`.
- O trace padrão do `dotnet-trace` amostra **tempo de relógio** de todas as threads, não CPU. Thread parada esperando também aparece: método no topo não prova consumo de CPU.
- `-accepteula` grava no registro o aceite da licença. Diga isso ao cliente.

## Como ler

Analise em um `lstack-investigador`, que devolve só o achado reduzido e os comandos. Abra o dump em Windows, com `dotnet-dump analyze <arquivo>` ou WinDbg com SOS. Se esta máquina não abre o arquivo, diga onde precisa ser aberto; não deduza o conteúdo.

| procura | comandos | o que indica |
| --- | --- | --- |
| deadlock ou espera | `clrthreads`, `clrstack -all`, `parallelstacks`, `syncblk` | quem segura o lock e quem espera; mesma pilha em todos os dumps |
| async preso | `dumpasync`, `threadpool`, `threadpoolqueue` | `.Result` ou `.Wait()` em muitas threads, fila crescendo |
| laço de CPU | `clrstack -all` nos 3 dumps | a mesma thread em execução no mesmo método |
| vazamento | `dumpheap -stat` nas duas capturas, `dumpheap -mt <mt>`, `gcroot <endereço>` | tipo que cresceu e a cadeia que o mantém vivo |
| queda | `pe`, `clrstack` | exceção, mensagem e ponto de origem |

- Trace: `dotnet-trace report lento.nettrace topN -n 20 --inclusive`. Para ver a árvore, `dotnet-trace convert lento.nettrace --format Speedscope`. O arquivo só é aberto localmente, nunca enviado a um site.
- Heap: `dotnet-gcdump report heap1.gcdump`, comparando os dois.
- Contador ou processo com memória alta, mas heap gerenciado estável, aponta para memória nativa (imagem, codec, interop). O `gcroot` não vai mostrar isso.

## Quando vale como prova

1. Ligue o achado ao código: tipo, método e `arquivo:linha` na versão do cliente. Sem símbolo, diga que não deu para mapear.
2. Uma captura só mostra um instante. Sem uma segunda captura ou uma comparação com processo saudável, o achado é **a hipótese mais forte**, não a causa.
3. Para confirmar, reproduza localmente com a mesma assinatura: mesma pilha, mesmo tipo crescendo.

Registre no diagnóstico: arquivo, formato, versão, comando usado, achado reduzido e o que falta para confirmar.
