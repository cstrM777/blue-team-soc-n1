# Playbook por Event ID (Windows) — "apareceu o ID X, o que eu faço?"

Formato: **O que é → Pergunta-chave → O que fazer → Quando escalar.**
Sempre anote: hora **UTC**, máquina, conta, IP/processo.

---

### 4625 — Logon falhou
- **Pergunta:** muitas falhas de um IP? Contra uma conta (brute force) ou várias (spraying)?
- **Fazer:** contar por IP e conta (`scripts/windows/Eventos-Criticos.ps1`). Ver *Status/SubStatus*: `0xC000006A` senha errada, `0xC0000064` usuário não existe.
- **Escalar:** se houver **4624** (sucesso) logo depois do mesmo IP/conta → `brute-force.md`.

### 4624 — Logon ok
- **Pergunta:** tipo 10 (RDP) ou 3 (rede) fora do padrão? Conta de serviço logando interativamente?
- **Fazer:** conferir origem, horário, tipo. Cruzar com 4672.
- **Escalar:** conta privilegiada vinda de IP externo/novo.

### 4672 — Privilégios especiais atribuídos
- **Pergunta:** essa conta deveria ser admin?
- **Fazer:** comparar com lista de admins conhecidos. Conta de pool (`IIS APPPOOL\...`) com 4672 é incomum.
- **Escalar:** conta nova ou de serviço.

### 4688 — Processo criado
- **Pergunta:** quem é o **pai**? (`w3wp.exe`, `winword.exe`, `outlook.exe`, `sqlservr.exe` → `cmd`/`powershell`/`certutil`/`bitsadmin` é alerta forte.)
- **Fazer:** ler *Process Command Line* inteira; calcular hash do binário; ver caminho (`Temp`, `AppData`, `Public`, `ProgramData`).
- **Escalar:** pai = servidor web/Office; comando codificado (`-enc`); download remoto.

### 4720 — Conta criada · 4722 habilitada · 4724/4723 senha resetada/alterada
- **Pergunta:** existe chamado de mudança para isso?
- **Fazer:** ver *Subject* (quem criou). Se foi `SYSTEM` ou conta de serviço, é suspeito.
- **Escalar:** sempre que não houver mudança aprovada. Desabilitar conta (com aprovação) e **não apagar** (evidência).

### 4732 / 4728 / 4756 — Membro adicionado a grupo (local / global / universal)
- **Fazer:** olhar o grupo (Administrators, Domain Admins, Remote Desktop Users).
- **Escalar:** qualquer adição a grupo privilegiado sem mudança.

### 4698 / 4702 — Tarefa agendada criada / alterada
- **Fazer:** ler o XML (`Windows\System32\Tasks\<nome>`): `<Author>`, `<Command>`, `<Arguments>`, gatilho. Nome que imita Windows (`WindowsTelemetry`, `Update`) + Author estranho = alerta.
- **Escalar:** comando em pasta temporária; Author de outra máquina.

### 7045 (System) / 4697 — Serviço instalado
- **Fazer:** ver `ImagePath`. `cmd /c`, `powershell`, caminho em Temp, nome aleatório → suspeito.
- **Escalar:** igual acima; PsExec deixa serviço `PSEXESVC`.

### 4648 — Logon com credenciais explícitas
- **Fazer:** quem usou credenciais de quem? Contexto: movimento lateral (`movimento-lateral.md`).

### 4768 / 4769 / 4771 / 4776 — Kerberos / NTLM
- **Fazer:** muitos 4769 de uma conta para vários serviços em segundos = Kerberoasting; 4776 em massa = tentativa de senha.
- **Escalar:** volume anômalo.

### 4740 — Conta bloqueada
- **Fazer:** descobrir de qual máquina vieram as tentativas (campo *Caller Computer Name*). Pode ser senha velha em serviço, ou ataque.

### 5140 / 5145 — Compartilhamento de rede acessado
- **Fazer:** `ADMIN$`, `C$`, `IPC$` acessados por conta comum = suspeito. Muitos arquivos lidos em sequência = possível coleta de dados.

### 1102 (Security) / 104 (System) — Log apagado
- **Pergunta:** quem? (*Subject*).
- **Fazer:** tratar como **evasão**. Verifique SIEM/forwarding: o que foi enviado antes? Preserve o que restar.
- **Escalar:** **sempre**.

### 4719 — Política de auditoria alterada · 4739 — política de domínio alterada
- **Escalar:** se não houver mudança planejada (atacante desligando auditoria).

### 7036 (System) — Serviço parou/iniciou
- **Fazer:** antivírus/EDR/Event Log parando = evasão.

### Defender 1116 / 1117 / 5001 / 5007
- 1116/1117 detecção/ação; **5001** proteção em tempo real desligada; **5007** configuração alterada (exclusões novas).

### Sysmon
1 processo · 3 rede · 7 DLL · 8 thread remota · 10 acesso a processo (LSASS = roubo de credencial) · 11 arquivo criado · 13 registro · 22 DNS · 23 arquivo apagado.

---

## Cola de consulta rápida (PowerShell)
```powershell
# Qualquer ID, últimas 24h, com mensagem curta
Get-WinEvent -FilterHashtable @{LogName='Security';Id=4720,4732,4698;StartTime=(Get-Date).AddDays(-1)} |
  Select TimeCreated,Id,@{n='Msg';e={$_.Message.Split("`n")[0]}}

# Em coleta OFFLINE (arquivo .evtx copiado)
Get-WinEvent -FilterHashtable @{Path='C:\coleta\Security.evtx';Id=4688}
```
