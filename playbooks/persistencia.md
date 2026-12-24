# Playbook – Persistência (o atacante quer voltar mesmo se você reiniciar)

**Regra:** achou 1 forma de persistência? **Procure as outras.** Quase sempre há mais de uma.

## Checklist Windows (ordem de probabilidade)
| # | Onde | Comando / ferramenta | Sinal ruim |
|---|---|---|---|
| 1 | Contas locais | `Get-LocalUser`, `net user` | Conta nova, nome de "serviço" (`svcbackup`), criada na data do incidente |
| 2 | Grupo Administrators / Remote Desktop Users | `Get-LocalGroupMember Administrators` | Membro que ninguém conhece |
| 3 | Tarefas agendadas | `Get-ScheduledTask`; pasta `Windows\System32\Tasks` | Nome que imita o Windows; `<Author>` de outra máquina; executa de Temp/ProgramData |
| 4 | Serviços | `Get-CimInstance Win32_Service` | `PathName` em Temp/AppData; sem aspas com espaço (unquoted path) |
| 5 | Run / RunOnce / Winlogon | `Triagem-Windows.ps1` (item 06) | Valor novo apontando para script |
| 6 | Pasta Startup | Item 10 do script | Arquivo novo |
| 7 | WMI (Event Subscription) | `Get-CimInstance -Namespace root\subscription -ClassName __EventConsumer` | Qualquer consumidor desconhecido |
| 8 | Web shell | `inetpub\wwwroot`, `aspnet_client` | `.aspx` novo, recebe comando por parâmetro |
| 9 | Chave SSH / RDP | `.ssh\authorized_keys`, `Remote Desktop Users` | Chave desconhecida |
| 10 | Autoruns | Sysinternals Autoruns (aba *Everything*, esconda entradas Microsoft) | Linha sem assinatura / sem publisher |

## Checklist Linux
- `crontab -l` de todos os usuários + `/etc/cron*`
- `systemctl list-timers`, `systemctl list-unit-files --state=enabled`
- `~/.ssh/authorized_keys` de **todos** os usuários, `/root/.ssh`
- `/etc/ld.so.preload`, `~/.bashrc`, `/etc/profile.d/`
- `find / -perm -4000 -type f` (SUID novo)
- Usuários com UID 0: `awk -F: '$3==0' /etc/passwd`
- Script pronto: `scripts/linux/auditoria_contas_linux.sh`

## O que fazer ao achar
1. **Não remova primeiro.** Fotografe/copie: caminho, hash, data, dono, conteúdo do XML/script.
2. Registre no relatório (o quê, onde, quando, quem criou).
3. Passe ao N2 para decidir remoção. Se tiver aprovação: desabilitar > remover (desabilitar é reversível).
4. Depois de remover: rode a triagem de novo para confirmar que não voltou.

## Dica de ouro
Compare **data de criação** do artefato com a **hora do 1º acesso malicioso**. Tudo criado depois é suspeito até prova contrária.
