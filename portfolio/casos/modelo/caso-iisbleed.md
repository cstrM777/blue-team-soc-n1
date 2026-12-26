# Caso: Servidor IIS comprometido — IISBleed / NemesIIS (laboratório)

**Tipo:** Web shell + criação de conta + tarefa agendada + exfiltração · **Fonte:** coleta de laboratório · **Ferramentas:** Notepad/PowerShell, Event Viewer, MFTECmd, `IIS-Triagem.ps1`, `analisa_iis_logs.py`

## 1. Cenário
Servidor Windows com IIS (ASP.NET clássico) comprometido. A coleta tem logs do IIS, `Security.evtx`, tarefas agendadas e `$MFT`.

## 2. Perguntas respondidas
1. Quando começou e de que IP? 2. Quantos erros 400 antes do 1º sucesso? 3. Qual web shell, tamanho e parâmetro? 4. Qual pool e quantos compiladores? 5. Que conta foi criada e quando? 6. Qual tarefa agendada e qual autor divergente? 7. Qual binário de privilégio (hash)? 8. Para onde e o que foi exfiltrado?

## 3. Linha do tempo (UTC)
| Hora | Evento | Fonte |
|---|---|---|
| 11:24:50 | 1ª requisição do IP 192.168.45.132 | IIS |
| 11:25:53 | 1º HTTP 200 (provável RCE) após 12 × HTTP 400 | IIS |
| 11:25–11:29 | `w3wp.exe` (DefaultAppPool) cria `vbc.exe`/`csc.exe` (8×) | Security 4688 |
| 11:29:06 | Conta `svcbackup` criada | Security 4720 |
| — | Tarefa `WindowsTelemetry` (Author `SOPRANOS\MAIL01$`) | Tasks XML |
| — | Compactação + envio para `IP:porta` | Security 4688 / $MFT |

## 4. Achados
Web shell `shell.aspx` (parâmetro `c`); persistência por conta e tarefa; autor divergente na tarefa sugere reaproveitamento de artefato de outra máquina (`MAIL01$`) → verificar movimento lateral.

## 5. IoCs (completar com os valores do caso)
IP de origem `192.168.45.132` · `IP:porta` de exfiltração: ____ · SHA-256 do binário de privilégio: ____

## 6. Como detectar mais rápido
- Alerta: `w3wp.exe` criando `cmd/vbc/csc/powershell`.
- Alerta: 4720 em servidor web.
- Alerta: `.aspx` novo em `wwwroot` (FIM).
- Alerta: rajada de HTTP 400 seguida de 200 do mesmo IP.

## 7. Prevenção
Patch do .NET Framework + reinício, trocar machineKey, WAF, restringir acesso administrativo, ligar 4688 com linha de comando, enviar logs para fora.

## 8. MITRE ATT&CK
T1190 (exploit app público) · T1505.003 (web shell) · T1059 (execução) · T1136.001 (conta local) · T1053.005 (tarefa agendada) · T1068 (privilégio) · T1560/T1041 (compactação e exfiltração).

> Complete os campos "____" com os valores do seu caso antes de publicar.
