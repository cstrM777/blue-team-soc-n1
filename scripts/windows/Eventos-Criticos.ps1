# AVISO: uso ACADEMICO, em ambiente controlado (VM de laboratorio ou sistema autorizado por escrito). Veja AVISO.md na raiz.
<#
.SYNOPSIS  Consulta eventos críticos de segurança nas últimas N horas (somente leitura).
.USO       .\Eventos-Criticos.ps1 -Horas 24
#>
param([int]$Horas = 24)
$ini = (Get-Date).AddHours(-$Horas)

function Buscar($titulo, $ids, $log = 'Security') {
    Write-Host "`n=== $titulo ===" -ForegroundColor Cyan
    Get-WinEvent -FilterHashtable @{LogName=$log; Id=$ids; StartTime=$ini} -ErrorAction SilentlyContinue |
        Select-Object TimeCreated, Id, @{n='Resumo';e={($_.Message -split "`n")[0]}} | Format-Table -AutoSize
}

Write-Host "`n=== Top origens de logon falho (4625) ===" -ForegroundColor Cyan
Get-WinEvent -FilterHashtable @{LogName='Security'; Id=4625; StartTime=$ini} -ErrorAction SilentlyContinue |
    ForEach-Object { ([xml]$_.ToXml()).Event.EventData.Data | Where-Object Name -eq 'IpAddress' | Select-Object -Expand '#text' } |
    Group-Object | Sort-Object Count -Descending | Select-Object -First 15 Count, Name | Format-Table -AutoSize

Buscar "Contas criadas/habilitadas (4720, 4722)" 4720,4722
Buscar "Alterações em grupos privilegiados (4728, 4732, 4756)" 4728,4732,4756
Buscar "Tarefas agendadas criadas (4698)" 4698
Buscar "Serviços instalados (4697)" 4697
Buscar "Serviço novo (7045)" 7045 'System'
Buscar "Log de auditoria apagado (1102)" 1102
Buscar "Log do sistema apagado (104)" 104 'System'
