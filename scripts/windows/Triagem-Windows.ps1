# AVISO: uso ACADEMICO, em ambiente controlado (VM de laboratorio ou sistema autorizado por escrito). Veja AVISO.md na raiz.
<#
.SYNOPSIS  Triagem rápida Windows (somente leitura). Executar como Administrador.
.USO       .\Triagem-Windows.ps1
#>
$out = "Triagem_$($env:COMPUTERNAME)_$(Get-Date -Format yyyyMMddTHHmmss)"
New-Item -ItemType Directory -Path $out | Out-Null

function Save($nome, [scriptblock]$cmd) {
    try { & $cmd | Out-String -Width 250 | Out-File "$out\$nome.txt" -Encoding utf8 }
    catch { "ERRO: $_" | Out-File "$out\$nome.txt" }
}

Save "01_sistema"        { Get-ComputerInfo | Select-Object CsName, OsName, OsVersion, OsLastBootUpTime, CsDomain }
Save "02_processos"      { Get-CimInstance Win32_Process | Select-Object ProcessId, ParentProcessId, Name, ExecutablePath, CommandLine }
Save "03_conexoes"       { Get-NetTCPConnection | Where-Object State -in 'Listen','Established' | Select-Object LocalAddress, LocalPort, RemoteAddress, RemotePort, State, OwningProcess }
Save "04_servicos"       { Get-CimInstance Win32_Service | Select-Object Name, State, StartMode, StartName, PathName }
Save "05_tarefas"        { Get-ScheduledTask | Where-Object State -ne 'Disabled' | Select-Object TaskPath, TaskName, State, @{n='Acao';e={($_.Actions | ForEach-Object { $_.Execute + ' ' + $_.Arguments }) -join ' | '}} }
Save "06_run_keys"       { 'HKLM:\Software\Microsoft\Windows\CurrentVersion\Run','HKLM:\Software\Microsoft\Windows\CurrentVersion\RunOnce','HKCU:\Software\Microsoft\Windows\CurrentVersion\Run','HKCU:\Software\Microsoft\Windows\CurrentVersion\RunOnce' | ForEach-Object { "== $_"; Get-ItemProperty $_ -ErrorAction SilentlyContinue } }
Save "07_admins_locais"  { Get-LocalGroupMember -Group 'Administrators' 2>$null; if (-not $?) { net localgroup administrators } }
Save "08_usuarios"       { Get-LocalUser | Select-Object Name, Enabled, LastLogon, PasswordLastSet, PasswordRequired }
Save "09_compartilhamentos" { Get-SmbShare }
Save "10_pasta_startup"  { Get-ChildItem "$env:ProgramData\Microsoft\Windows\Start Menu\Programs\StartUp","$env:APPDATA\Microsoft\Windows\Start Menu\Programs\Startup" -ErrorAction SilentlyContinue }
Save "11_arquivos_exec_recentes" { Get-ChildItem $env:TEMP,"$env:APPDATA","$env:PUBLIC" -Recurse -Include *.exe,*.dll,*.ps1,*.vbs,*.bat,*.js -ErrorAction SilentlyContinue | Where-Object LastWriteTime -gt (Get-Date).AddDays(-3) | Select-Object FullName, LastWriteTime, Length }
Save "12_defender"       { Get-MpComputerStatus | Select-Object AMServiceEnabled, RealTimeProtectionEnabled, AntivirusSignatureLastUpdated; Get-MpThreatDetection | Select-Object -First 20 }
Save "13_dns_cache"      { Get-DnsClientCache | Select-Object Entry, Data -First 300 }

Get-ChildItem $out -File | Get-FileHash -Algorithm SHA256 | Out-File "$out\SHA256SUMS.txt"
Compress-Archive -Path $out -DestinationPath "$out.zip"
Write-Host "Concluído: $out.zip"
