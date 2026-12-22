# Catálogo de causas

Use como lista de partida, não como resposta. Uma hipótese só entra no diferencial se ela produzir **o sintoma relatado** num passo da rotina mapeada. Cada item traz a assinatura típica, que ajuda a cruzar com os fatos.

## Leitura rápida dos fatos

| fato | aponta para |
| --- | --- |
| só um cliente, mesma versão funciona em outros | ambiente, configuração, dado específico, volume |
| só alguns estudos, modalidades ou equipamentos | dado de entrada (tags, transfer syntax, charset, tamanho) |
| intermitente, sem padrão de dado | rede, antivírus, concorrência, recurso esgotado, timeout |
| em certo horário | job agendado, backup, varredura do antivírus, carga, rotação de log |
| começou numa data | mudança: versão nossa, Windows Update, atualização do antivírus, equipamento novo, troca de rede ou certificado |
| todos os clientes a partir de uma versão | regressão no código (rode **why** e considere `git bisect` com o caso) |
| trava, CPU alta ou processo que cai | deadlock, laço, async bloqueado, exceção não tratada (veja [forensics-dotnet.md](forensics-dotnet.md)) |
| piora com o tempo desde o restart | vazamento de memória ou handles, fila crescendo, tabela crescendo sem índice |
| funciona como administrador e falha como serviço | permissões da conta de serviço, unidade mapeada, perfil do usuário, UAC |

## Código e lógica

- Exceção engolida (`catch {}`, `catch (Exception) { log.Debug }`) que transforma falha em "não acontece nada". Assinatura: nenhum erro no log, e o efeito não ocorre.
- Valor padrão silencioso quando o campo não existe (tag ausente vira `""` ou `0`, e o fluxo segue errado).
- Comparação sensível a caixa, espaço ou acento (AE Title, Patient ID com espaço no fim, nomes com acento).
- Parse dependente de cultura: `double.Parse("1.5")` em `pt-BR`, `DateTime.Parse` sem formato. Assinatura: funciona em servidor `en-US` e falha em `pt-BR`.
- Fuso e horário de verão: comparações de data, jobs à meia-noite, `DateTime.Now` versus UTC.
- Concorrência: duas threads ou dois serviços processando o mesmo estudo, check-then-act no banco, arquivo lido antes de terminar de ser escrito.
- Limites: lote fixo, paginação que perde itens, `int` estourando, string truncada, buffer fixo.
- Caminho que só roda em certa versão ou configuração (feature flag, `#if`, chave de configuração antiga).
- Regressão: uma correção antiga com efeito colateral (rode **why**).

## Dado de entrada: DICOM

- **Transfer Syntax** `(0002,0010)`: compressão sem codec disponível (JPEG 2000 `1.2.840.10008.1.2.4.90/.91`, JPEG-LS `.4.80/.81`, JPEG Lossless `.4.70`, RLE `.5`, Deflated `.1.99`), ou Big Endian `1.2.840.10008.1.2.2`. Assinatura: só um equipamento ou só uma modalidade; falha ao abrir a imagem ou gerar a miniatura.
- **Charset** `(0008,0005)`: ausente com nomes acentuados, `ISO_IR 100` versus `ISO_IR 192` (UTF-8), escapes ISO 2022, ou valor múltiplo. Assinatura: nome com caracteres estranhos, busca que não encontra o paciente, duplicidade de paciente.
- **Identificadores** `(0010,0020)` Patient ID, `(0010,0010)` Patient Name: vazios, com espaço no fim, com tamanho além da VR (LO 64, PN 64 por componente), com `^` e `=` em PN.
- **UIDs** `(0020,000D)` Study, `(0020,000E)` Series, `(0008,0018)` SOP Instance: duplicados entre estudos diferentes (equipamento mal configurado), com mais de 64 caracteres, componente com zero à esquerda ou caractere inválido. Assinatura: imagens que "somem", se misturam ou sobrescrevem outras.
- **SOP Class** `(0008,0016)`: classe que não foi aceita na associação (SR, PR, KO, Enhanced MR/CT, Secondary Capture) ou que a rotina não trata.
- **Pixel** `(0028,0002/0004/0100/0101/0103)`, `(7FE0,0010)`: Photometric Interpretation incomum (YBR_FULL_422, PALETTE COLOR), 12 bits armazenados em 16, sinal, pixel data encapsulado ou com tamanho indefinido.
- **Multiframe e tamanho** `(0028,0008)` Number of Frames: estudos grandes (tomossíntese, US cine, Enhanced CT) que estouram memória, timeout ou limite de tamanho de arquivo ou campo.
- **Datas e horas** `(0008,0020/0030)`, `(0010,0030)`, offset `(0008,0201)`: formato fora do padrão (`DD/MM/YYYY`), hora com fração, vazio.
- **Codificação do arquivo:** sem preâmbulo `DICM` (dataset cru, não é Part 10), Implicit versus Explicit VR, VR errado no arquivo, tamanho ímpar, sequências (SQ) com tamanho indefinido e aninhamento fundo, tags privadas com creator ausente.
- **Campos usados no roteamento ou no vínculo:** Accession Number `(0008,0050)`, Modality `(0008,0060)`, Station Name `(0008,1010)`, Institution `(0008,0080)`, Requested Procedure ID. Vazios ou diferentes do RIS ou da worklist.

Técnica: compare o dump de tags de um arquivo que falha com um que funciona, do mesmo equipamento quando possível. Tag por tag, a diferença costuma apontar o culpado.

## Rede e comunicação DICOM (DIMSE)

- **AE Title:** diferença de caixa, espaço, mais de 16 caracteres, chamado versus chamador trocados. Assinatura: associação rejeitada (`A-ASSOCIATE-RJ`, motivo "called/calling AE not recognized").
- **Presentation context** não aceito (SOP Class ou Transfer Syntax não negociados). Assinatura: associação aceita, mas o envio de certa classe falha.
- **C-MOVE:** o servidor abre uma **nova conexão de volta** para o destino. Um firewall que libera a saída mas bloqueia a entrada no destino quebra o C-MOVE, enquanto o C-FIND funciona. Assinatura clássica: "a busca funciona, mas a recuperação não".
- Porta bloqueada ou errada (104, 11112, portas customizadas), firewall do Windows por perfil de rede (Domínio, Privada, Pública), firewall de borda, NAT.
- Timeouts (ARTIM, DIMSE, socket) curtos para estudos grandes ou link lento. Max PDU incompatível.
- MTU e fragmentação em VPN: pacotes pequenos passam e estudos grandes travam no meio.
- DNS resolvendo para o IP errado, IPv6 versus IPv4, proxy interceptando HTTP/DICOMweb, inspeção TLS no firewall.
- TLS: TLS 1.2 desabilitado em Windows antigo, certificado expirado ou cadeia incompleta, cipher suite incompatível.

## Antivírus, EDR e segurança

- Varredura em tempo real **travando o arquivo** enquanto a aplicação escreve, renomeia ou move. Assinatura: `IOException` com "being used by another process" ou sharing violation, intermitente, pior em estudos grandes.
- **Quarentena ou exclusão** de arquivos `.dcm` ou sem extensão (falso positivo). Assinatura: o arquivo "some" depois de recebido.
- Latência de I/O por varredura: tudo fica lento, timeouts encadeados.
- EDR bloqueando o executável, a injeção de DLL, a conexão de saída ou o processo filho.
- Política de grupo (GPO) alterando permissão, firewall ou execução de scripts.

## Sistema operacional e recursos

- Conta de serviço sem permissão na pasta ou no compartilhamento, unidade mapeada (`Z:`) invisível para serviços (use UNC), credencial expirada.
- Caminho com mais de 260 caracteres, caracteres especiais no caminho.
- Disco cheio (dados, temp, log, log de transação do banco), cota.
- Processo 32 bits com limite de cerca de 2 GB (estudos grandes), handles ou GDI esgotados, memória do servidor.
- Cultura e região do Windows (separador decimal, formato de data), fuso e horário de verão, relógio dessincronizado (Kerberos, certificados, tokens).
- Runtime .NET ou Visual C++ redistributable ausente ou de outra versão, atualização do Windows que trocou o comportamento.

## Banco de dados

- Timeout por consulta lenta: índice faltando em tabela que cresceu, estatísticas desatualizadas, parameter sniffing. Assinatura: piora com o volume, só no cliente grande.
- Locks e deadlocks com jobs concorrentes. Assinatura: intermitente, em horário de carga.
- Collation sensível a acento ou caixa diferente entre os clientes, `varchar` versus `nvarchar` perdendo caracteres.
- Truncamento (campo menor que o dado), constraint violada em silêncio.
- Versão do schema diferente da esperada pela aplicação (script de atualização que não rodou).
- Pool de conexões esgotado, conexão derrubada por firewall ociosa.
- Log de transação cheio, banco em modo somente leitura ou suspeito.

## Configuração, versão e integração

- Configuração diferente de uma instalação que funciona (compare os arquivos: `appsettings`, `.config`, registro, tabelas de parâmetros).
- Componentes em versões misturadas (serviço atualizado e cliente não, ou o contrário).
- Integrações: RIS/HL7 (mensagem fora de ordem, segmento faltando), PACS externo, worklist com dados divergentes, equipamento com firmware novo.
- Licença, limites de licença, recurso desabilitado para o cliente.
