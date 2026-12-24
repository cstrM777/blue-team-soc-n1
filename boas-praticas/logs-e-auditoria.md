# Boas práticas — logs e auditoria (o que ligar ANTES do incidente)

Sem log, não há investigação. Ligue isto antes de precisar.

## Windows
| Ajuste | Para quê | Como |
|---|---|---|
| Auditoria "Process Creation" (4688) | Ver cada processo criado | `auditpol /set /subcategory:"Process Creation" /success:enable` |
| Incluir linha de comando no 4688 | Ver os argumentos | GPO *Include command line in process creation events* (ou `reg add HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System\Audit /v ProcessCreationIncludeCmdLine_Enabled /t REG_DWORD /d 1 /f`) |
| Auditoria de logon, conta, grupo, tarefa | 4624/4625/4720/4732/4698 | `auditpol /set /category:"Logon/Logoff","Account Management" /success:enable /failure:enable` + subcategoria *Other Object Access Events* para 4698 |
| PowerShell Script Block Logging | Ver scripts executados (4104) | GPO *Turn on PowerShell Script Block Logging* |
| Sysmon | Rede, DLL, acesso ao LSASS, DNS | Sysmon + configuração aberta (SwiftOnSecurity ou Olaf Hartong "sysmon-modular") |
| Tamanho dos logs | Não sobrescrever em horas | Security ≥ 1 GB (`wevtutil sl Security /ms:1073741824`) |
| Encaminhamento | Atacante apaga log local | WEF/Wazuh/SIEM |
| IIS: campos completos | Ver IP, URI, UA, tempo | No IIS Manager → Logging → marcar `Date, Time, Client IP, Method, URI Stem, URI Query, Status, User-Agent, Referer` |

Verificar o que já está ligado:
```powershell
auditpol /get /category:*
```

## Linux
- `auditd` com regras para `/etc/passwd`, `/etc/shadow`, `sudoers`, `execve`.
- `rsyslog` enviando para servidor remoto.
- `journalctl` persistente (`Storage=persistent` em `/etc/systemd/journald.conf`).
- Sincronizar relógio (`chrony`/`ntp`) — **sem hora certa a linha do tempo não fecha**.

## Retenção sugerida
| Tipo | Mínimo |
|---|---|
| Logs de segurança críticos | 90 dias online + 1 ano arquivado |
| Logs de rede/firewall | 30–90 dias |
| IIS / aplicação | 90 dias |

## Todos os logs em UTC
Padronize **UTC** nos relatórios. Anote o fuso da máquina ao coletar.
