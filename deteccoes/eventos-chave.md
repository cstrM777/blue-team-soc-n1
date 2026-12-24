# Eventos que todo N1 deve conhecer

## Windows (Security)
| ID | Significado | Atenção quando |
|---|---|---|
| 4624 / 4625 | Logon ok / falho | Tipo 10 (RDP) e 3 (rede) fora do padrão; muitas falhas |
| 4648 | Logon com credenciais explícitas | Movimento lateral |
| 4672 | Privilégios especiais atribuídos | Conta inesperada |
| 4688 | Processo criado | Office gerando cmd/powershell |
| 4720 / 4722 | Conta criada / habilitada | Fora de mudança planejada |
| 4728 / 4732 / 4756 | Adicionado a grupo privilegiado | Sempre revisar |
| 4698 | Tarefa agendada criada | Persistência |
| 4697 / 7045 | Serviço instalado | Persistência |
| 1102 / 104 | Log de auditoria/sistema apagado | Evasão, escalar |
| 4768 / 4769 | Kerberos TGT/TGS | Volume anômalo (Kerberoasting) |

## Sysmon
1 (processo), 3 (rede), 7 (DLL), 8 (CreateRemoteThread), 10 (acesso a processo, ex.: LSASS), 11 (arquivo), 13 (registro), 22 (DNS).

## Linux
- `/var/log/auth.log` ou `/var/log/secure`: ssh, sudo, su
- `journalctl -u ssh`, `last`, `lastb`, `/var/log/audit/audit.log`
- Cron: `/var/log/cron` ou syslog
- Padrões suspeitos: `sudo` por usuário incomum, novas chaves em `authorized_keys`, shell reverso em cron.

## Ideias de detecção (traduza para sua linguagem de regras/Sigma)
1. Muitas falhas de logon seguidas de sucesso na mesma conta/origem.
2. Criação de conta + adição a grupo admin em curto intervalo.
3. Office/navegador iniciando PowerShell, cmd, mshta, wscript.
4. PowerShell com comando codificado ou download de conteúdo remoto.
5. Limpeza de logs (1102/104) e desativação de antivírus.
6. Acesso ao processo LSASS por processo que não seja de segurança.
7. Tarefa agendada ou serviço novo apontando para pasta temporária/AppData.
8. Conexões periódicas (beacon) com intervalo regular para um único destino.
9. Volume de saída muito acima do baseline para um host.
10. Login de VPN de dois países em curto intervalo (viagem impossível).
