# AVISO: uso ACADEMICO, em ambiente controlado (VM de laboratorio ou sistema autorizado por escrito). Veja AVISO.md na raiz.
<#
.SYNOPSIS  Auditoria de contas do Active Directory (requer módulo RSAT ActiveDirectory). Somente leitura.
#>
Import-Module ActiveDirectory
$limite = (Get-Date).AddDays(-90)

Write-Host "`n== Membros de grupos privilegiados" -ForegroundColor Cyan
'Domain Admins','Enterprise Admins','Schema Admins','Administrators','Account Operators','Backup Operators' | ForEach-Object {
    Write-Host "-- $_"; Get-ADGroupMember $_ -Recursive -ErrorAction SilentlyContinue | Select-Object Name, SamAccountName, objectClass }

Write-Host "`n== Contas habilitadas sem logon há mais de 90 dias" -ForegroundColor Cyan
Get-ADUser -Filter {Enabled -eq $true} -Properties LastLogonDate | Where-Object { $_.LastLogonDate -lt $limite } | Select-Object Name, LastLogonDate

Write-Host "`n== Senha nunca expira" -ForegroundColor Cyan
Get-ADUser -Filter {PasswordNeverExpires -eq $true -and Enabled -eq $true} | Select-Object Name, SamAccountName

Write-Host "`n== Contas com SPN (alvo de Kerberoasting)" -ForegroundColor Cyan
Get-ADUser -Filter {ServicePrincipalName -like '*'} -Properties ServicePrincipalName | Select-Object Name, ServicePrincipalName

Write-Host "`n== Contas criadas nos últimos 7 dias" -ForegroundColor Cyan
Get-ADUser -Filter {Created -gt $((Get-Date).AddDays(-7))} -Properties Created | Select-Object Name, Created
