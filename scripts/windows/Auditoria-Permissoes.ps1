# AVISO: uso ACADEMICO, em ambiente controlado (VM de laboratorio ou sistema autorizado por escrito). Veja AVISO.md na raiz.
<#
.SYNOPSIS  Procura permissões e configurações que ajudam o atacante (somente leitura). Executar como Administrador.
.USO       .\Auditoria-Permissoes.ps1
#>
function Titulo($t) { Write-Host "`n=== $t ===" -ForegroundColor Cyan }

Titulo '1) Membros do grupo Administrators (confira cada nome)'
try { Get-LocalGroupMember Administrators | Select-Object Name, ObjectClass, PrincipalSource | Format-Table -AutoSize } catch { net localgroup administrators }

Titulo '2) Contas locais: habilitadas, sem senha obrigatória ou criadas recentemente'
Get-LocalUser | Select-Object Name, Enabled, PasswordRequired, PasswordLastSet, LastLogon | Format-Table -AutoSize
Write-Host '(PasswordRequired=False ou conta nova/desconhecida = suspeito)'

Titulo '3) Grupos sensíveis: Remote Desktop Users, Remote Management Users, Backup Operators'
foreach ($g in 'Remote Desktop Users', 'Remote Management Users', 'Backup Operators') {
    Write-Host "-- $g"; try { Get-LocalGroupMember $g -ErrorAction Stop | Select-Object Name | Format-Table -HideTableHeaders } catch { Write-Host '   (vazio ou inexistente)' }
}

Titulo '4) Compartilhamentos SMB e quem acessa'
Get-SmbShare | Select-Object Name, Path, Description | Format-Table -AutoSize
Get-SmbShare | Where-Object { $_.Name -notmatch '^(ADMIN\$|C\$|IPC\$)$' } | ForEach-Object {
    Write-Host "-- $($_.Name)"; Get-SmbShareAccess $_.Name | Select-Object AccountName, AccessRight | Format-Table -HideTableHeaders }

Titulo '5) Pastas críticas com "Everyone"/"Users" podendo ESCREVER'
$alvos = "$env:SystemDrive\inetpub\wwwroot", "$env:ProgramFiles", "${env:ProgramFiles(x86)}", "$env:SystemRoot\System32\Tasks"
foreach ($a in $alvos) {
    if (-not (Test-Path $a)) { continue }
    $acl = Get-Acl $a
    $ruins = $acl.Access | Where-Object { $_.IdentityReference -match 'Everyone|BUILTIN\\Users|Authenticated Users' -and $_.FileSystemRights -match 'Write|Modify|FullControl' -and $_.AccessControlType -eq 'Allow' }
    if ($ruins) { Write-Host "ATENÇÃO $a" -ForegroundColor Yellow; $ruins | Select-Object IdentityReference, FileSystemRights | Format-Table -AutoSize } else { Write-Host "ok  $a" }
}

Titulo '6) Serviços com caminho sem aspas e com espaço (risco de escalonamento)'
Get-CimInstance Win32_Service | Where-Object { $_.PathName -and $_.PathName -notmatch '^"' -and $_.PathName -match '^[A-Za-z]:\\.* .*\.exe' -and $_.PathName -notmatch '^C:\\Windows\\' } |
    Select-Object Name, StartName, PathName | Format-Table -AutoSize -Wrap

Titulo '7) Serviços rodando como SYSTEM a partir de pastas graváveis (Temp, AppData, ProgramData, Public)'
Get-CimInstance Win32_Service | Where-Object { $_.PathName -match '\\(Temp|AppData|ProgramData|Users\\Public)\\' } | Select-Object Name, State, StartName, PathName | Format-Table -AutoSize -Wrap

Titulo '8) Protocolos legados e proteções'
$smb1 = (Get-SmbServerConfiguration).EnableSMB1Protocol
Write-Host "SMBv1 habilitado: $smb1   (esperado: False)"
$rdpOff = [bool](Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\Terminal Server').fDenyTSConnections
Write-Host "RDP habilitado: $(-not $rdpOff)   (se True, confirme que só é acessível por VPN/IP autorizado)"
$nla = (Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\Terminal Server\WinStations\RDP-Tcp' -ErrorAction SilentlyContinue).UserAuthentication
Write-Host "RDP exige NLA: $nla   (esperado: 1)"
try { $mp = Get-MpComputerStatus; Write-Host "Defender tempo real: $($mp.RealTimeProtectionEnabled) | assinaturas: $($mp.AntivirusSignatureLastUpdated)" } catch {}
Get-NetFirewallProfile | Select-Object Name, Enabled, DefaultInboundAction | Format-Table -AutoSize

Titulo '9) Auditoria de linha de comando em processos (4688) ligada?'
$v = (Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System\Audit' -ErrorAction SilentlyContinue).ProcessCreationIncludeCmdLine_Enabled
Write-Host "ProcessCreationIncludeCmdLine_Enabled = $v   (esperado: 1)"

Write-Host "`nInterpretação: item inesperado → anote nome, caminho e data; escale ao N2. Não altere antes de documentar."
