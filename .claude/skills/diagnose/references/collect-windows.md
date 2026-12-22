# Comandos de coleta (Windows, somente leitura)

Base para montar o `coleta.md` ou o `coleta.ps1` de um caso. Escolha só o que decide alguma hipótese aberta. Todos estes comandos **só leem**. Alguns pedem PowerShell como administrador, e isso vem indicado.

Antes de entregar o script, confira cada linha: nada de `Set-*`, `Remove-*`, `Stop-*`, `Restart-*`, `netsh ... set`, `reg add`, nem escrita fora da pasta de saída.

## Esqueleto do coleta.ps1

```powershell
# coleta.ps1 - somente leitura. Gera um zip na Área de Trabalho para devolver ao suporte.
$ErrorActionPreference = 'Continue'
$out = Join-Path $env:TEMP ("coleta-" + (Get-Date -Format 'yyyyMMdd-HHmmss'))
New-Item -ItemType Directory -Path $out | Out-Null
function Save($name, [scriptblock]$cmd) {
  try { & $cmd 2>&1 | Out-File -Encoding utf8 (Join-Path $out "$name.txt") }
  catch { $_ | Out-File -Encoding utf8 (Join-Path $out "$name.ERRO.txt") }
}
# ... chamadas Save "nome" { comando } ...
Compress-Archive -Path "$out\*" -DestinationPath "$([Environment]::GetFolderPath('Desktop'))\$(Split-Path $out -Leaf).zip"
Write-Host "Pronto: devolva o arquivo .zip da Área de Trabalho."
```

## Sistema e recursos

```powershell
Save "os" { Get-ComputerInfo | Select-Object OsName,OsVersion,OsBuildNumber,OsArchitecture,CsTotalPhysicalMemory,TimeZone,OsLocale }
Save "cultura" { Get-Culture; Get-WinSystemLocale; [System.Globalization.CultureInfo]::CurrentCulture.NumberFormat.NumberDecimalSeparator }
Save "discos" { Get-PSDrive -PSProvider FileSystem | Select-Object Name,Used,Free,Root }
Save "hotfixes" { Get-HotFix | Sort-Object InstalledOn -Descending | Select-Object -First 30 }
Save "dotnet" { dotnet --list-runtimes; Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\NET Framework Setup\NDP\v4\Full' | Select-Object Release,Version }
Save "relogio" { w32tm /query /status }
Save "processo-<app>" { Get-Process -Name '<processo>' -ErrorAction SilentlyContinue | Select-Object Name,Id,StartTime,WorkingSet64,PrivateMemorySize64,HandleCount,@{n='Threads';e={$_.Threads.Count}},Path }
# Processo 32 ou 64 bits: no Gerenciador de Tarefas, aba Detalhes, coluna "Plataforma".
Save "servicos" { Get-CimInstance Win32_Service | Where-Object Name -like '*<app>*' | Select-Object Name,State,StartMode,StartName,PathName }
```

## Permissões e caminhos

```powershell
Save "acl-pasta-dados" { Get-Acl '<caminho da pasta de dados>' | Format-List }
Save "compartilhamentos" { Get-SmbMapping; net use }
```

## Rede e DICOM

```powershell
Save "porta-pacs" { Test-NetConnection -ComputerName '<host>' -Port <porta> -InformationLevel Detailed }
Save "dns" { Resolve-DnsName '<host>' }
Save "portas-escutando" { Get-NetTCPConnection -State Listen | Where-Object LocalPort -in <portas> }
Save "firewall-perfis" { Get-NetFirewallProfile | Select-Object Name,Enabled,DefaultInboundAction,DefaultOutboundAction }
Save "firewall-regras-app" { Get-NetFirewallRule -Enabled True | Where-Object DisplayName -like '*<app>*' | Get-NetFirewallPortFilter }
Save "mtu" { Get-NetIPInterface -AddressFamily IPv4 | Select-Object InterfaceAlias,NlMtu }
```

DCMTK, se estiver instalado (ou levado num pendrive pelo suporte):

```text
echoscu -v -aet <AE_LOCAL> -aec <AE_REMOTO> <host> <porta>      # C-ECHO: associação e AE Titles
findscu -v -S -aet <AE_LOCAL> -aec <AE_REMOTO> -k QueryRetrieveLevel=STUDY -k StudyInstanceUID=<uid> <host> <porta>
dcmdump +P 0002,0010 +P 0008,0005 +P 0008,0016 +P 0028,0008 <arquivo.dcm>   # tags específicas
dcmdump <arquivo.dcm> > dump.txt                                             # dump completo (contém dados do paciente)
```

Para testar o C-MOVE, o destino precisa aceitar a conexão de entrada vinda do PACS. Teste a porta **no sentido contrário**: rode o `Test-NetConnection` a partir do servidor PACS para o destino.

## Antivírus e segurança

```powershell
Save "defender-status" { Get-MpComputerStatus | Select-Object AMServiceEnabled,RealTimeProtectionEnabled,AntivirusSignatureLastUpdated }
Save "defender-deteccoes" { Get-MpThreatDetection | Sort-Object InitialDetectionTime -Descending | Select-Object -First 50 }   # admin
Save "defender-exclusoes" { Get-MpPreference | Select-Object ExclusionPath,ExclusionProcess,ExclusionExtension }             # admin
Save "antivirus-instalados" { Get-CimInstance -Namespace root/SecurityCenter2 -ClassName AntiVirusProduct -ErrorAction SilentlyContinue }
```

Antivírus de terceiros: peça ao cliente o log de quarentena e de bloqueios do console do produto, filtrando pelo caminho da pasta de dados e pelo executável da aplicação.

## Logs

```powershell
Save "eventos-aplicacao" { Get-WinEvent -FilterHashtable @{LogName='Application'; StartTime=(Get-Date).AddDays(-<dias>)} -MaxEvents 2000 | Where-Object { $_.LevelDisplayName -in 'Error','Warning' } | Format-List TimeCreated,ProviderName,Id,Message }
Save "eventos-sistema" { Get-WinEvent -FilterHashtable @{LogName='System'; StartTime=(Get-Date).AddDays(-<dias>); Level=1,2,3} -MaxEvents 1000 | Format-List TimeCreated,ProviderName,Id,Message }
Copy-Item '<pasta de logs da aplicação>\*' -Destination (Join-Path $out 'logs-app') -Recurse -ErrorAction SilentlyContinue
```

## Banco (SQL Server, somente leitura)

```sql
SELECT @@VERSION, SERVERPROPERTY('Collation') AS server_collation, DATABASEPROPERTYEX(DB_NAME(), 'Collation') AS db_collation;
-- versão do schema da aplicação (ajuste à tabela de versão do projeto)
SELECT TOP 5 * FROM <tabela_de_versao> ORDER BY 1 DESC;
-- sessões bloqueadas agora
SELECT r.session_id, r.blocking_session_id, r.wait_type, r.wait_time, t.text
FROM sys.dm_exec_requests r CROSS APPLY sys.dm_exec_sql_text(r.sql_handle) t WHERE r.blocking_session_id <> 0;
-- uso do log de transação
DBCC SQLPERF(LOGSPACE);
-- tamanho das tabelas da rotina
EXEC sp_spaceused '<tabela>';
```

## Privacidade

Dumps DICOM, logs e consultas trazem dado de paciente. O zip volta por canal seguro, fica em `.lstack/<id>/` (gitignored) e não é anexado em ticket público nem em PR. Para citar um valor, anonimize.
