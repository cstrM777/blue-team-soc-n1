# AVISO: uso ACADEMICO, em ambiente controlado (VM de laboratorio ou sistema autorizado por escrito). Veja AVISO.md na raiz.
<#
.SYNOPSIS  Calcula SHA-256 de arquivos/pastas, grava CSV de evidência e compara com lista anterior.
.USO       .\Hash-Arquivos.ps1 -Caminho C:\inetpub\wwwroot -Coletor "Seu Nome" -Saida hashes.csv
           .\Hash-Arquivos.ps1 -Caminho C:\inetpub\wwwroot -Comparar hashes_antigo.csv     # mostra NOVOS/ALTERADOS/REMOVIDOS
           .\Hash-Arquivos.ps1 -Caminho C:\Temp\binario.exe                                # um arquivo só
#>
param(
    [Parameter(Mandatory)][string]$Caminho,
    [string]$Saida = 'hashes.csv',
    [string]$Coletor = $env:USERNAME,
    [string]$Comparar
)
$agora = (Get-Date).ToUniversalTime().ToString('yyyy-MM-dd HH:mm:ss') + 'Z'
$itens = if ((Get-Item $Caminho).PSIsContainer) { Get-ChildItem $Caminho -Recurse -File -Force -ErrorAction SilentlyContinue } else { Get-Item $Caminho }

$res = foreach ($f in $itens) {
    try {
        $h = Get-FileHash $f.FullName -Algorithm SHA256 -ErrorAction Stop
        [pscustomobject]@{ hora_utc = $agora; coletor = $Coletor; host = $env:COMPUTERNAME; caminho = $f.FullName; sha256 = $h.Hash.ToLower(); tamanho = $f.Length }
    } catch { Write-Warning "Não consegui ler $($f.FullName): $($_.Exception.Message)" }
}
$res | Export-Csv $Saida -NoTypeInformation -Encoding UTF8
Write-Host "$(@($res).Count) arquivos → $Saida"
if (@($res).Count -le 3) { $res | Format-List caminho, sha256, tamanho; Write-Host "Consulta sem enviar o arquivo: https://www.virustotal.com/gui/file/$($res[0].sha256)" }

if ($Comparar) {
    $velho = @{}; Import-Csv $Comparar | ForEach-Object { $velho[$_.caminho] = $_.sha256 }
    $novo  = @{}; $res | ForEach-Object { $novo[$_.caminho] = $_.sha256 }
    Write-Host "`n== NOVOS";      $novo.Keys  | Where-Object { -not $velho.ContainsKey($_) } | Sort-Object
    Write-Host "`n== ALTERADOS";  $novo.Keys  | Where-Object { $velho.ContainsKey($_) -and $velho[$_] -ne $novo[$_] } | Sort-Object
    Write-Host "`n== REMOVIDOS";  $velho.Keys | Where-Object { -not $novo.ContainsKey($_) } | Sort-Object
}
