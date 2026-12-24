# AVISO: uso ACADEMICO, em ambiente controlado (VM de laboratorio ou sistema autorizado por escrito). Veja AVISO.md na raiz.
<#
.SYNOPSIS  Isola este computador da rede, deixando passar SÓ o IP do analista. MODO TESTE por padrão.
.USO       .\Isolar-Host.ps1 -IpAnalista 10.0.0.50                  # só mostra o que faria
           .\Isolar-Host.ps1 -IpAnalista 10.0.0.50 -Executar        # aplica o isolamento
           .\Isolar-Host.ps1 -Desfazer                              # remove o isolamento
.NOTAS     - Execute como Administrador, SOMENTE com aprovação do N2/gestor, e depois de coletar logs e estado vivo.
           - Se o IP do analista estiver errado, você perde o acesso remoto. Se puder, prefira o isolamento do EDR.
           - Regras de bloqueio vencem as de permissão no Windows Firewall; por isso bloqueamos "tudo MENOS o IP do analista".
#>
param(
    [string]$IpAnalista,
    [switch]$Executar,
    [switch]$Desfazer
)
$grupo = 'SOC-ISOLAMENTO'

if ($Desfazer) {
    Get-NetFirewallRule -Group $grupo -ErrorAction SilentlyContinue | Remove-NetFirewallRule
    Write-Host 'Isolamento removido.'; return
}
if (-not $IpAnalista -or $IpAnalista -notmatch '^(\d{1,3}\.){3}\d{1,3}$') { throw 'Informe -IpAnalista com um IPv4 válido.' }

function ParaNumero([string]$ip) { $b = [Net.IPAddress]::Parse($ip).GetAddressBytes(); [uint64]($b[0] * 16777216 + $b[1] * 65536 + $b[2] * 256 + $b[3]) }
function ParaIp([uint64]$n) { "{0}.{1}.{2}.{3}" -f [math]::Floor($n / 16777216), ([math]::Floor($n / 65536) % 256), ([math]::Floor($n / 256) % 256), ($n % 256) }

$n = ParaNumero $IpAnalista
$faixas = @()
if ($n -gt 0)          { $faixas += "0.0.0.0-$(ParaIp ($n - 1))" }
if ($n -lt 4294967295) { $faixas += "$(ParaIp ($n + 1))-255.255.255.255" }

Write-Host "Permitido: somente $IpAnalista. Bloqueado: $($faixas -join ' e ') (entrada e saída) + todo IPv6."
if (-not $Executar) { Write-Host '[TESTE] Nada foi alterado. Rode com -Executar para aplicar.'; return }

foreach ($dir in 'Inbound', 'Outbound') {
    New-NetFirewallRule -DisplayName "SOC isolamento IPv4 ($dir)" -Group $grupo -Direction $dir -Action Block -RemoteAddress $faixas -Profile Any | Out-Null
    New-NetFirewallRule -DisplayName "SOC isolamento IPv6 ($dir)" -Group $grupo -Direction $dir -Action Block -RemoteAddress '::/0' -Profile Any | Out-Null
}
Write-Host "Isolado em $((Get-Date).ToUniversalTime().ToString('s'))Z por $env:USERNAME. Registre no ticket. Para desfazer: .\Isolar-Host.ps1 -Desfazer"
