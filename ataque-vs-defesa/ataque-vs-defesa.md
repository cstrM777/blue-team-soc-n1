# Ataque × Defesa — como o atacante pensa e como você responde

Foco **defensivo**: o que o atacante faz, **onde aparece no log** e **o que fazer**. Baseado nas táticas do [MITRE ATT&CK](https://attack.mitre.org/) (IDs entre parênteses; confira no site).

## Cadeia do ataque (visão simples)
```
Entrada → Execução → Persistência → Privilégio → Credenciais → Lateral → Coleta → Saída → Cobrir rastros
```

| Etapa | Método comum (o que ele faz) | Onde você vê | Defesa / resposta N1 |
|---|---|---|---|
| **Reconhecimento** (T1595) | Varredura de portas e URLs; muitos 404/400 | Log do IIS/nginx, firewall, IDS | Bloquear IP, rate limit, WAF |
| **Entrada: vulnerabilidade** (T1190) | Explorar app exposto (IIS/NemesIIS, Log4Shell, ProxyShell) | Log web, `w3wp.exe` criando processos | Patch, WAF, remover exposição → `playbooks/iis-webshell-rce.md` |
| **Entrada: senha** (T1110, T1078) | Brute force, spraying, credencial vazada | 4625 → 4624 | MFA, bloqueio, VPN → `playbooks/brute-force.md` |
| **Entrada: phishing** (T1566) | Anexo/link malicioso | E-mail gateway, 4688 Office→cmd | Treino, bloqueio de macro → `playbooks/phishing.md` |
| **Execução** (T1059) | PowerShell/cmd/VBS/WMI | 4688, Sysmon 1, PowerShell 4104 | Script Block Logging, AppLocker/WDAC |
| **Persistência** (T1136, T1053, T1543, T1505.003) | Conta nova, tarefa, serviço, web shell | 4720, 4698, 7045, arquivo novo | `playbooks/persistencia.md` |
| **Escalonamento** (T1068, T1134) | Exploit local, token do SYSTEM | 4688 binário estranho → SYSTEM, 4672 | Patch, menor privilégio |
| **Evasão** (T1070, T1562) | Apagar logs, desligar AV | 1102, 104, Defender 5001 | `playbooks/limpeza-de-logs-evasao.md` |
| **Roubo de credenciais** (T1003) | Dump do LSASS, SAM, NTDS | Sysmon 10 (alvo lsass.exe), 4688 | Credential Guard, EDR, LAPS |
| **Descoberta** (T1087, T1046) | `whoami`, `net user`, `netstat`, scan interno | 4688 em sequência | Alerta para rajada de comandos de enumeração |
| **Movimento lateral** (T1021, T1550) | RDP, SMB, WinRM, pass-the-hash | 4624 tipo 3/10, 4648, 5140 | `playbooks/movimento-lateral.md`; segmentar |
| **Coleta e Exfiltração** (T1560, T1041) | Compactar e enviar | 4688 `7z`/`curl`, volume de saída | `playbooks/exfiltracao-dados.md` |
| **Impacto** (T1486) | Ransomware, destruição | Arquivos renomeados, `vssadmin` | `playbooks/ransomware-inicial.md` |

## "Detecção de graça": 10 comportamentos que quase nunca são normais
1. Servidor web (`w3wp.exe`, `httpd`, `nginx`) iniciando shell.
2. Office iniciando PowerShell/cmd.
3. Conta criada e colocada em Administrators em poucos minutos.
4. Log apagado.
5. Tarefa agendada com nome de "Windows" e Author estranho.
6. Processo em `Temp`/`Public` abrindo conexão de saída.
7. RDP entre servidores.
8. `rundll32`/`regsvr32`/`mshta` baixando algo.
9. Muitos 4625 de um IP + 4624 do mesmo IP.
10. Processo tocando em `lsass.exe` que não seja segurança.

## Método rápido de defesa (camadas)
1. **Reduzir exposição** (fechar portas, patch, VPN).
2. **Reduzir valor da credencial** (MFA, senhas únicas, LAPS).
3. **Ver tudo** (logs centralizados, Sysmon, alertas básicos).
4. **Conter rápido** (isolar host, bloquear IP, desabilitar conta).
5. **Aprender** (relatório + nova regra de detecção).

## Exercício (portfolio)
Escolha 3 linhas da tabela, reproduza **em laboratório seu** (VMs isoladas) e documente: o que fiz, qual log gerou, que regra detectaria.
