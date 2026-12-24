# AVISO: uso ACADEMICO, em ambiente controlado (VM de laboratorio ou sistema autorizado por escrito). Veja AVISO.md na raiz.
<#
.SYNOPSIS  Verifica portas TCP abertas em um host SEU (ou autorizado). Não precisa de nmap.
.USO       .\Scan-Portas.ps1 -Alvo 192.168.1.10
           .\Scan-Portas.ps1 -Alvo 192.168.1.10 -Portas 20..1024
           .\Scan-Portas.ps1 -Alvo servidor01 -Portas 22,80,443,3389
.AVISO     Só use em sistemas que você administra ou tem autorização por escrito.
#>
param(
    [Parameter(Mandatory)][string]$Alvo,
    [int[]]$Portas = @(21,22,23,25,53,80,110,135,139,143,389,443,445,636,993,1433,1521,3306,3389,5432,5900,5985,5986,8080,8443),
    [int]$TimeoutMs = 700
)
$nomes  = @{21='FTP';22='SSH';23='TELNET';25='SMTP';53='DNS';80='HTTP';110='POP3';135='RPC';139='NetBIOS';143='IMAP';389='LDAP';443='HTTPS';
            445='SMB';636='LDAPS';993='IMAPS';1433='MSSQL';1521='Oracle';3306='MySQL';3389='RDP';5432='Postgres';5900='VNC';5985='WinRM';5986='WinRM-S';8080='HTTP-alt';8443='HTTPS-alt'}
$risco  = 21,23,135,139,445,3389,5900,5985
Write-Host "Alvo: $Alvo | $((Get-Date).ToUniversalTime().ToString('s'))Z (UTC) | $($Portas.Count) portas"

# Dispara todas as conexões ao mesmo tempo e espera (mais rápido que uma por uma)
$tarefas = foreach ($p in $Portas) {
    $c = New-Object System.Net.Sockets.TcpClient
    [pscustomobject]@{ Porta = $p; Cliente = $c; Tarefa = $c.ConnectAsync($Alvo, $p) }
}
$limite = (Get-Date).AddMilliseconds($TimeoutMs)
while ((Get-Date) -lt $limite -and ($tarefas | Where-Object { -not $_.Tarefa.IsCompleted })) { Start-Sleep -Milliseconds 50 }

$abertas = @()
foreach ($t in $tarefas) {
    $ok = $t.Tarefa.IsCompleted -and -not $t.Tarefa.IsFaulted -and $t.Cliente.Connected
    if ($ok) {
        $nome = if ($nomes.ContainsKey($t.Porta)) { $nomes[$t.Porta] } else { '?' }
        $aviso = if ($risco -contains $t.Porta) { 'confira se precisa estar aberta' } else { '' }
        $abertas += [pscustomobject]@{ Porta = $t.Porta; Servico = $nome; Atencao = $aviso }
    }
    $t.Cliente.Close()
}
if ($abertas) { $abertas | Sort-Object Porta | Format-Table -AutoSize } else { Write-Host 'Nenhuma porta aberta (ou filtrada por firewall).' }
Write-Host "Total abertas: $($abertas.Count). Porta aberta sem dono conhecido = investigar."
