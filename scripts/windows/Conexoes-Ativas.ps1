# AVISO: uso ACADEMICO, em ambiente controlado (VM de laboratorio ou sistema autorizado por escrito). Veja AVISO.md na raiz.
<#
.SYNOPSIS  Mostra o que escuta e com quem a máquina fala, com processo, caminho e assinatura (somente leitura).
.USO       .\Conexoes-Ativas.ps1            (como Administrador, para ver todos os processos)
           .\Conexoes-Ativas.ps1 -Csv       (também grava conexoes.csv)
#>
param([switch]$Csv)

$procs = @{}
Get-CimInstance Win32_Process | ForEach-Object { $procs[[int]$_.ProcessId] = $_ }

function Info($pid_) {
    $p = $procs[[int]$pid_]
    if (-not $p) { return [pscustomobject]@{ Nome = '?'; Caminho = '?'; Assinado = '?'; Pai = '?' } }
    $ass = '?'
    if ($p.ExecutablePath -and (Test-Path $p.ExecutablePath)) {
        $ass = (Get-AuthenticodeSignature $p.ExecutablePath).Status
    }
    $pai = $procs[[int]$p.ParentProcessId]
    [pscustomobject]@{ Nome = $p.Name; Caminho = $p.ExecutablePath; Assinado = $ass; Pai = $(if ($pai) { $pai.Name } else { "($($p.ParentProcessId))" }) }
}

$cache = @{}
$privado = '^(10\.|192\.168\.|172\.(1[6-9]|2\d|3[01])\.|127\.|::1|fe80|0\.0\.0\.0|::$)'
$lista = Get-NetTCPConnection | Where-Object State -in 'Established', 'Listen' | ForEach-Object {
    if (-not $cache.ContainsKey($_.OwningProcess)) { $cache[$_.OwningProcess] = Info $_.OwningProcess }
    $i = $cache[$_.OwningProcess]
    $flag = @()
    if ($i.Assinado -notin 'Valid', '?') { $flag += 'SEM-ASSINATURA' }
    if ($i.Caminho -match '\\(Temp|AppData|Users\\Public|ProgramData)\\') { $flag += 'CAMINHO-SUSPEITO' }
    if ($_.State -eq 'Established' -and $_.RemoteAddress -notmatch $privado -and $_.RemotePort -in 4444, 1337, 31337, 9001, 8081) { $flag += 'PORTA-C2?' }
    [pscustomobject]@{
        Estado = $_.State; Local = "$($_.LocalAddress):$($_.LocalPort)"; Remoto = "$($_.RemoteAddress):$($_.RemotePort)"
        PID = $_.OwningProcess; Processo = $i.Nome; Pai = $i.Pai; Assinatura = $i.Assinado; Caminho = $i.Caminho; Alerta = ($flag -join ',')
    }
}

Write-Host "`n=== 1) ESCUTANDO (serviços) ===" -ForegroundColor Cyan
$lista | Where-Object Estado -eq 'Listen' | Sort-Object { [int]($_.Local -replace '.*:') } -Unique |
    Select-Object Local, Processo, Caminho, Alerta | Format-Table -AutoSize

Write-Host "=== 2) IPs REMOTOS com mais conexões estabelecidas ===" -ForegroundColor Cyan
$lista | Where-Object { $_.Estado -eq 'Established' } | Group-Object { ($_.Remoto -replace ':\d+$') } |
    Sort-Object Count -Descending | Select-Object -First 15 Count, Name | Format-Table -AutoSize

Write-Host "=== 3) Conexões EXTERNAS (fora de rede privada) ===" -ForegroundColor Cyan
$ext = $lista | Where-Object { $_.Estado -eq 'Established' -and ($_.Remoto -replace ':\d+$') -notmatch $privado }
$ext | Select-Object Remoto, Processo, Pai, Assinatura, Alerta | Format-Table -AutoSize

Write-Host "=== 4) COM ALERTA (confira primeiro) ===" -ForegroundColor Yellow
$alerta = $lista | Where-Object Alerta
if ($alerta) { $alerta | Format-Table Estado, Local, Remoto, Processo, Pai, Caminho, Alerta -AutoSize } else { Write-Host 'nenhuma' }

if ($Csv) { $lista | Export-Csv conexoes.csv -NoTypeInformation -Encoding UTF8; Write-Host "Gravado: conexoes.csv" }
Write-Host "Dica: IP estranho → AbuseIPDB/VirusTotal. Processo sem assinatura em AppData/Temp → calcule o hash e escale."
