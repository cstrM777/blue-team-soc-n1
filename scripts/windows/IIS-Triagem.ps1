# AVISO: uso ACADEMICO, em ambiente controlado (VM de laboratorio ou sistema autorizado por escrito). Veja AVISO.md na raiz.
<#
.SYNOPSIS
  Triagem automática de servidor IIS comprometido (web shell / RCE tipo NemesIIS).
  Automatiza o playbook "iis-webshell-rce.md": 1ª requisição, HTTP 400, 1º 200, web shell, 4688/4720/4698/7045/1102,
  tarefas agendadas com autor divergente, hashes e linha do tempo em UTC. SOMENTE LEITURA.

.USO
  # Coleta OFFLINE (pasta com a estrutura C\ copiada do servidor):
  .\IIS-Triagem.ps1 -Coleta D:\caso\coleta\C
  # No próprio servidor (como Administrador):
  .\IIS-Triagem.ps1 -Coleta C:\ -Vivo
  # Já sabe o IP do atacante:
  .\IIS-Triagem.ps1 -Coleta D:\caso\coleta\C -IpAtacante 192.168.45.132

.SAÍDA  Pasta Saida_IIS_<data>\ com: 01_iis_resumo.txt, 02_webshells.csv, 03_eventos.csv, 04_tarefas.csv, 99_linha_do_tempo.csv

.NOTAS
  - Horários em UTC. Logs do IIS já são UTC; os eventos do Windows são convertidos.
  - 4688 só tem linha de comando se a auditoria estava ligada. Se vier vazio, anote isso no relatório.
  - Datas de arquivos de coleta copiada podem ser da cópia, não do ataque: confirme no $MFT (MFTECmd).
#>
param(
    [Parameter(Mandatory)][string]$Coleta,
    [string]$IpAtacante,
    [switch]$Vivo,                     # lê o log de eventos do próprio servidor em vez de arquivos .evtx
    [string]$Saida = ".\Saida_IIS_$((Get-Date).ToString('yyyyMMdd_HHmmss'))"
)
$ErrorActionPreference = 'Continue'
New-Item -ItemType Directory -Path $Saida -Force | Out-Null
$resumo = Join-Path $Saida '01_iis_resumo.txt'
function Say([string]$t) { Write-Host $t; $t | Out-File $resumo -Append -Encoding utf8 }
function Utc($d) { $d.ToUniversalTime().ToString('yyyy-MM-dd HH:mm:ss') }

$pLogsIIS = Join-Path $Coleta 'inetpub\logs\LogFiles'
$pWww     = Join-Path $Coleta 'inetpub\wwwroot'
$pEvt     = Join-Path $Coleta 'Windows\System32\winevt\Logs'
$pTasks   = Join-Path $Coleta 'Windows\System32\Tasks'
$linha    = New-Object System.Collections.Generic.List[object]    # linha do tempo
function Marca($hora, $fonte, $oque, $detalhe) { $linha.Add([pscustomobject]@{ hora_utc = $hora; fonte = $fonte; evento = $oque; detalhe = $detalhe }) }

Say "=== IIS-Triagem | $(Utc (Get-Date)) UTC | Coleta: $Coleta ==="

# ---------------------------------------------------------------- 1) LOGS DO IIS
Say "`n[1] LOGS DO IIS"
$regs = New-Object System.Collections.Generic.List[object]
$assin = @{
    'NemesIIS cookieless (S( / (X()' = '/\((?:S|X)\('
    "NemesIIS '/.../'"               = '/\.\.\./'
    'NemesIIS aspas/unicode'         = '%E2%80%(?:9C|9D|A8)|[\u201C\u201D\u2028]'
    'WinSxS / aspnet_webadmin'       = 'winsxs|aspnet_webadmin'
    'Path traversal'                 = '\.\./|\.\.\\|\.\.%2f|%2e%2e'
    'Webshell _vti_xxxxxx.aspx'      = '/_vti_[0-9a-f]{6}\.aspx'
    'Parametro de comando'           = '(^|&)(cmd|exec|command|c)='
    'Log4Shell/Shellshock'           = '\$\{jndi:|\(\)\s*\{'
}
if (Test-Path $pLogsIIS) {
    foreach ($arq in Get-ChildItem $pLogsIIS -Recurse -Filter *.log) {
        $campos = $null; $linhas = @()
        foreach ($l in [IO.File]::ReadLines($arq.FullName)) {
            if ($l.StartsWith('#Fields:')) { $campos = $l.Substring(8).Trim().Split(' '); continue }
            if ($l.StartsWith('#') -or -not $l.Trim() -or -not $campos) { continue }
            $p = $l.Split(' '); if ($p.Count -ne $campos.Count) { continue }
            $o = [ordered]@{}; for ($i = 0; $i -lt $campos.Count; $i++) { $o[$campos[$i]] = $p[$i] }
            $o['_ts'] = "$($o['date']) $($o['time'])"; $o['_arq'] = $arq.Name
            $regs.Add([pscustomobject]$o)
        }
    }
}
if ($regs.Count -eq 0) { Say '  Nenhum log do IIS lido (caminho/permissão?).' }
else {
    $regs = $regs | Sort-Object _ts
    Say "  $($regs.Count) requisições | $($regs[0]._ts) → $($regs[-1]._ts) (UTC)"
    $top = $regs | Where-Object { $_.'sc-status' -match '^[45]' } | Group-Object 'c-ip' | Sort-Object Count -Descending | Select-Object -First 5
    Say '  IPs com mais erros 4xx/5xx:'; $top | ForEach-Object { Say ("    {0,-16} {1}" -f $_.Name, $_.Count) }
    if (-not $IpAtacante -and $top) { $IpAtacante = $top[0].Name; Say "  → IP escolhido automaticamente: $IpAtacante (use -IpAtacante para forçar outro)" }

    $meus = @($regs | Where-Object { $_.'c-ip' -eq $IpAtacante })
    if ($meus.Count) {
        $n400 = @($meus | Where-Object { $_.'sc-status' -eq '400' }).Count
        $idxErro = 0; for ($i = 0; $i -lt $meus.Count; $i++) { if ($meus[$i].'sc-status' -match '^[45]') { $idxErro = $i; break } }
        $rce = $meus[$idxErro..($meus.Count - 1)] | Where-Object { $_.'sc-status' -eq '200' } | Select-Object -First 1
        Say "  1ª requisição do IP : $($meus[0]._ts)  $($meus[0].'cs-method') $($meus[0].'cs-uri-stem')"
        Say "  HTTP 400 (nº)       : $n400"
        if ($rce) { Say "  1º HTTP 200 após erros (provável 1º RCE): $($rce._ts)  $($rce.'cs-uri-stem')" }
        Marca ($meus[0]._ts) 'IIS' '1ª requisição do atacante' "$IpAtacante $($meus[0].'cs-uri-stem')"
        if ($rce) { Marca ($rce._ts) 'IIS' '1º HTTP 200 após erros (provável RCE)' "$IpAtacante $($rce.'cs-uri-stem')" }
    }
    Say '  Assinaturas de ataque:'
    foreach ($k in $assin.Keys) {
        $achou = @($regs | Where-Object { ("$($_.'cs-uri-stem')?$($_.'cs-uri-query')") -match "(?i)$($assin[$k])" })
        if ($achou) { Say ("    - {0}: {1} ocorrências, 1ª em {2}" -f $k, $achou.Count, $achou[0]._ts); Marca ($achou[0]._ts) 'IIS' "Assinatura: $k" "$($achou[0].'c-ip') $($achou[0].'cs-uri-stem')" }
    }
    $regs | Where-Object { $_.'c-ip' -eq $IpAtacante } | Select-Object '_ts', 'c-ip', 'cs-method', 'cs-uri-stem', 'cs-uri-query', 'sc-status' |
        Export-Csv (Join-Path $Saida '01b_iis_requisicoes_atacante.csv') -NoTypeInformation -Encoding UTF8
}
$desde = if ($meus -and $meus.Count) { [datetime]::ParseExact($meus[0]._ts, 'yyyy-MM-dd HH:mm:ss', $null) } else { [datetime]'2000-01-01' }

# ---------------------------------------------------------------- 2) WEB SHELL
Say "`n[2] WEB SHELL (arquivos .aspx/.ashx/.asmx/.config/.dll alterados desde a 1ª requisição)"
$shells = @()
if (Test-Path $pWww) {
    $cand = Get-ChildItem $pWww -Recurse -File -Force -ErrorAction SilentlyContinue | Where-Object { $_.Extension -match '^\.(aspx|ashx|asmx|config|dll|asp|php)$' }
    foreach ($f in $cand) {
        $recente = ($f.LastWriteTimeUtc -ge $desde) -or ($f.CreationTimeUtc -ge $desde)
        $txt = ''; if ($f.Extension -match 'aspx|ashx|asmx|asp') { $txt = Get-Content $f.FullName -Raw -ErrorAction SilentlyContinue }
        $param = ([regex]::Matches($txt, 'Request(?:\.(?:Form|QueryString|Params))?\s*[\[\(]\s*["'']([^"'']+)["'']') | ForEach-Object { $_.Groups[1].Value } | Select-Object -Unique) -join ','
        $perigo = $txt -match '(?i)Process\.Start|cmd\.exe|powershell|WScript\.Shell|eval\(|Assembly\.Load|FromBase64String'
        if ($recente -or $perigo -or $f.Name -match '^_vti_[0-9a-f]{6}\.aspx$') {
            $shells += [pscustomobject]@{
                arquivo = $f.FullName.Replace($Coleta, ''); tamanho_bytes = $f.Length; criado_utc = Utc $f.CreationTimeUtc; alterado_utc = Utc $f.LastWriteTimeUtc
                parametros_request = $param; palavras_perigosas = $perigo; sha256 = (Get-FileHash $f.FullName -Algorithm SHA256).Hash.ToLower()
            }
            if ($recente) { Marca (Utc $f.LastWriteTimeUtc) 'Arquivo' 'Arquivo web novo/alterado' $f.Name }
        }
    }
}
if ($shells) { $shells | Export-Csv (Join-Path $Saida '02_webshells.csv') -NoTypeInformation -Encoding UTF8; $shells | ForEach-Object { Say ("  {0} | {1} bytes | param: {2} | perigoso: {3}" -f $_.arquivo, $_.tamanho_bytes, $_.parametros_request, $_.palavras_perigosas); Say "      sha256 $($_.sha256)" } }
else { Say '  nenhum candidato (confira se wwwroot foi coletado).' }

# ---------------------------------------------------------------- 3) EVENTOS DO WINDOWS
Say "`n[3] EVENTOS (Security: 4688, 4720, 4722, 4732, 4698, 1102 | System: 7045, 104)"
function Ler-Eventos($log, $ids) {
    $filtro = @{ Id = $ids }
    if ($Vivo) { $filtro.LogName = $log } else { $filtro.Path = Join-Path $pEvt "$log.evtx" ; if (-not (Test-Path $filtro.Path)) { Say "  (sem $log.evtx)"; return } }
    try { Get-WinEvent -FilterHashtable $filtro -ErrorAction Stop } catch { if ($_.Exception.Message -notmatch 'No events') { Say "  aviso $log : $($_.Exception.Message)" } }
}
function Dados($ev) { $h = @{}; ([xml]$ev.ToXml()).Event.EventData.Data | ForEach-Object { if ($_.Name) { $h[$_.Name] = $_.'#text' } }; $h }

$linhaEv = @()
$sec = Ler-Eventos 'Security' @(4688, 4720, 4722, 4732, 4698, 1102)
$sys = Ler-Eventos 'System' @(7045, 104)
foreach ($ev in @($sec) + @($sys)) {
    if (-not $ev) { continue }
    $t = $ev.TimeCreated.ToUniversalTime(); if ($t -lt $desde.AddMinutes(-5)) { continue }    # só depois da 1ª requisição
    $d = Dados $ev; $det = ''; $tipo = ''; $pular = $false
    switch ($ev.Id) {
        4688 { $pai = $d['ParentProcessName']; $novo = $d['NewProcessName']
               $interessa = ($pai -match 'w3wp\.exe') -or ($novo -match '(?i)\\(cmd|powershell|csc|vbc|whoami|net1?|netstat|tasklist|schtasks|certutil|bitsadmin|curl|7z|rar|tar)\.exe$')
               if (-not $interessa) { $pular = $true } else { $tipo = '4688 processo criado'; $det = "pai=$pai | novo=$novo | conta=$($d['SubjectUserName']) | cmd=$($d['CommandLine'])" } }
        4720 { $tipo = '4720 CONTA CRIADA';        $det = "nova=$($d['TargetUserName']) | criada por=$($d['SubjectUserName'])" }
        4722 { $tipo = '4722 conta habilitada';    $det = "conta=$($d['TargetUserName']) | por=$($d['SubjectUserName'])" }
        4732 { $tipo = '4732 entrou em grupo local'; $det = "membro=$($d['MemberSid']) | grupo=$($d['TargetUserName']) | por=$($d['SubjectUserName'])" }
        4698 { $tipo = '4698 TAREFA CRIADA';       $det = "tarefa=$($d['TaskName']) | por=$($d['SubjectUserName'])" }
        1102 { $tipo = '1102 LOG DE SEGURANÇA APAGADO'; $det = "por=$($d['SubjectUserName'])" }
        7045 { $tipo = '7045 SERVIÇO INSTALADO';   $det = "serviço=$($d['ServiceName']) | imagem=$($d['ImagePath'])" }
        104  { $tipo = '104 LOG APAGADO';          $det = '' }
    }
    if ($pular) { continue }
    $linhaEv += [pscustomobject]@{ hora_utc = Utc $t; id = $ev.Id; tipo = $tipo; detalhe = $det }
    Marca (Utc $t) 'Evtx' $tipo $det
}
$linhaEv = $linhaEv | Sort-Object hora_utc
if ($linhaEv) { $linhaEv | Export-Csv (Join-Path $Saida '03_eventos.csv') -NoTypeInformation -Encoding UTF8 }
$c4688 = @($linhaEv | Where-Object id -eq 4688)
$compil = @($c4688 | Where-Object { $_.detalhe -match '(?i)novo=.*\\(vbc|csc)\.exe' })
Say "  4688 relevantes: $($c4688.Count) | compiladores vbc/csc filhos do w3wp: $($compil.Count)  (nº de vezes que o exploit rodou)"
$pool = ($c4688 | Where-Object { $_.detalhe -match 'w3wp' } | Select-Object -First 1).detalhe
if ($pool) { Say "  conta do pool (exemplo): $(([regex]::Match($pool, 'conta=([^ |]+)')).Groups[1].Value)" }
foreach ($e in $linhaEv | Where-Object { $_.id -in 4720, 4698, 7045, 1102, 104 }) { Say ("  {0}  {1}  {2}" -f $e.hora_utc, $e.tipo, $e.detalhe) }
if (-not $c4688.Count) { Say '  ⚠ Nenhum 4688 relevante: auditoria de processo/linha de comando pode estar desligada, ou o log foi apagado.' }
$conta = $linhaEv | Where-Object id -eq 4720 | Select-Object -First 1
if ($conta) {
    Say "`n  Janela de escalonamento de privilégio (processos entre o 1º RCE e a conta criada):"
    $ini = if ($rce) { [datetime]::ParseExact($rce._ts, 'yyyy-MM-dd HH:mm:ss', $null) } else { $desde }
    $linhaEv | Where-Object { $_.id -eq 4688 -and $_.hora_utc -ge (Utc $ini) -and $_.hora_utc -le $conta.hora_utc } | ForEach-Object { Say ("    {0} {1}" -f $_.hora_utc, $_.detalhe) }
    Say '  → Procure aí um .exe estranho (nome/caminho). Calcule o SHA-256:  certutil -hashfile <arquivo> SHA256'
}

# ---------------------------------------------------------------- 4) TAREFAS AGENDADAS
Say "`n[4] TAREFAS AGENDADAS (arquivos em Windows\System32\Tasks criados/alterados desde a 1ª requisição)"
$tarefas = @()
if (Test-Path $pTasks) {
    foreach ($f in Get-ChildItem $pTasks -Recurse -File -ErrorAction SilentlyContinue) {
        $xml = Get-Content $f.FullName -Raw -ErrorAction SilentlyContinue
        $autor = [regex]::Match($xml, '<Author>([^<]*)</Author>').Groups[1].Value
        $cmd = [regex]::Match($xml, '<Command>([^<]*)</Command>').Groups[1].Value
        $args_ = [regex]::Match($xml, '<Arguments>([^<]*)</Arguments>').Groups[1].Value
        $novo = ($f.LastWriteTimeUtc -ge $desde) -or ($f.CreationTimeUtc -ge $desde)
        $estranho = $cmd -match '(?i)\\(Temp|AppData|ProgramData|Users\\Public)\\|powershell|cmd\.exe|wscript|mshta|rundll32'
        if ($novo -or $estranho) {
            $tarefas += [pscustomobject]@{ tarefa = $f.FullName.Replace($pTasks, ''); autor = $autor; comando = "$cmd $args_"; criado_utc = Utc $f.CreationTimeUtc; alterado_utc = Utc $f.LastWriteTimeUtc; recente = $novo }
            if ($novo) { Marca (Utc $f.LastWriteTimeUtc) 'Tarefa' 'Tarefa nova/alterada' "$($f.Name) autor=$autor cmd=$cmd" }
        }
    }
}
if ($tarefas) {
    $tarefas | Export-Csv (Join-Path $Saida '04_tarefas.csv') -NoTypeInformation -Encoding UTF8
    $tarefas | ForEach-Object { Say ("  {0} | autor: {1} | {2}" -f $_.tarefa, $_.autor, $_.comando) }
    Say "  → Autor que NÃO é uma conta humana/da empresa (ex.: DOMINIO\OUTRAMAQUINA`$) é divergente: anote."
} else { Say '  nada suspeito encontrado.' }

# ---------------------------------------------------------------- 5) LINHA DO TEMPO
$linha | Sort-Object hora_utc | Export-Csv (Join-Path $Saida '99_linha_do_tempo.csv') -NoTypeInformation -Encoding UTF8
Say "`n[5] Linha do tempo (UTC) gravada em 99_linha_do_tempo.csv ($($linha.Count) marcas)"
$linha | Sort-Object hora_utc | Select-Object -First 25 | ForEach-Object { Say ("    {0}  [{1}] {2}  {3}" -f $_.hora_utc, $_.fonte, $_.evento, $_.detalhe) }

Say "`nPENDENTE (manual): exfiltração → olhar 4688 após a criação da conta (compactação + envio IP:porta) e tamanho do arquivo apagado no `$MFT:"
Say '   MFTECmd.exe -f "<coleta>\$MFT" --csv . --csvf mft.csv   → abrir no Timeline Explorer e ver FileSize / InUse=False.'
Say "Pronto. Saída em: $Saida"
