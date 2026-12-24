# AVISO: uso ACADEMICO, em ambiente controlado (VM de laboratorio ou sistema autorizado por escrito). Veja AVISO.md na raiz.
<#
.SYNOPSIS  Copia os logs do Windows/IIS ANTES que o atacante apague. Gera SHA-256 de tudo. Executar como Administrador.
.USO       .\Preservar-Logs.ps1 -Destino E:\evidencias      (ideal: disco/compartilhamento externo)
           .\Preservar-Logs.ps1                              (cria pasta local; copie para fora depois)
#>
param([string]$Destino = ".\logs_preservados_$($env:COMPUTERNAME)_$((Get-Date).ToUniversalTime().ToString('yyyyMMddTHHmmssZ'))")
New-Item -ItemType Directory -Path $Destino -Force | Out-Null
$evtx = Join-Path $Destino 'evtx'; New-Item -ItemType Directory -Path $evtx -Force | Out-Null

# 1) Logs de eventos (wevtutil exporta mesmo com o log em uso)
$logs = 'Security', 'System', 'Application', 'Microsoft-Windows-PowerShell/Operational', 'Microsoft-Windows-Sysmon/Operational',
        'Microsoft-Windows-TaskScheduler/Operational', 'Microsoft-Windows-TerminalServices-RemoteConnectionManager/Operational',
        'Microsoft-Windows-WinRM/Operational', 'Microsoft-Windows-Windows Defender/Operational', 'Microsoft-Windows-WMI-Activity/Operational'
foreach ($l in $logs) {
    $nome = ($l -replace '[/ ]', '_') + '.evtx'
    wevtutil epl "$l" (Join-Path $evtx $nome) 2>$null
    if ($LASTEXITCODE -eq 0) { Write-Host "ok   $l" } else { Write-Host "falta $l" -ForegroundColor DarkGray }
}

# 2) IIS, tarefas agendadas e arquivos pequenos de configuração
$extras = @{
    'iis_logs'  = "$env:SystemDrive\inetpub\logs\LogFiles"
    'tarefas'   = "$env:SystemRoot\System32\Tasks"
    'prefetch'  = "$env:SystemRoot\Prefetch"
    'iis_conf'  = "$env:SystemRoot\System32\inetsrv\config"
}
foreach ($k in $extras.Keys) {
    if (Test-Path $extras[$k]) { Copy-Item $extras[$k] (Join-Path $Destino $k) -Recurse -Force -ErrorAction SilentlyContinue; Write-Host "ok   $($extras[$k])" }
}

# 3) Estado vivo (some ao reiniciar)
$vivo = Join-Path $Destino 'estado_vivo.txt'
@(
    "Coleta UTC: $((Get-Date).ToUniversalTime().ToString('s'))Z | Host: $env:COMPUTERNAME | Operador: $env:USERNAME | Fuso local: $((Get-TimeZone).Id)",
    '--- sessoes', (quser 2>&1 | Out-String),
    '--- conexoes', (netstat -ano | Out-String),
    '--- processos', (Get-CimInstance Win32_Process | Select-Object ProcessId, ParentProcessId, Name, ExecutablePath, CommandLine | Format-Table -AutoSize | Out-String -Width 300)
) | Out-File $vivo -Encoding utf8

# 4) Hash de tudo (cadeia de custódia)
Get-ChildItem $Destino -Recurse -File | Where-Object Name -ne 'SHA256SUMS.csv' |
    Get-FileHash -Algorithm SHA256 | Select-Object Hash, Path | Export-Csv (Join-Path $Destino 'SHA256SUMS.csv') -NoTypeInformation -Encoding UTF8

Write-Host "`nPronto: $Destino"
Write-Host 'Próximo passo: copie para local externo e registre a cadeia de custódia (boas-praticas/evidencias-e-cadeia-de-custodia.md).'
