# Playbook – Movimento lateral (atacante pulando de máquina em máquina)

**Ideia simples:** depois de entrar numa máquina, o atacante usa **contas e protocolos legítimos** (RDP, SMB, WinRM, SSH) para chegar a outras. O que denuncia é o **padrão**: conta ou origem que nunca fez isso, fora de hora, em muitas máquinas seguidas.

## Passo 1 — Defina o ponto de partida
- Qual máquina e qual conta já estão comprometidas? (Use o playbook anterior.)
- Hora do 1º sinal. Tudo que a conta/máquina fez depois dessa hora é suspeito.

## Passo 2 — Procure por protocolo

| Protocolo | Porta | Evento / log | O que procurar |
|---|---|---|---|
| **RDP** | 3389 | 4624 **tipo 10** (ou 7 = reconexão); 4778/4779; TerminalServices-RemoteConnectionManager 1149 | Conta ou IP novo; servidor→servidor (estações e servidores normalmente não usam RDP entre si) |
| **SMB / admin share** | 445 | 4624 **tipo 3**; 5140/5145 (`ADMIN$`, `C$`, `IPC$`) | Muitas máquinas em minutos; acesso a `ADMIN$` + serviço novo (7045) = estilo PsExec |
| **Serviço remoto** | 445/135 | 7045 / 4697 com nome aleatório ou `cmd /c` | Serviço criado e removido logo depois |
| **WinRM / PowerShell remoto** | 5985/5986 | 4624 tipo 3 + processo `wsmprovhost.exe` (4688) | Quem nunca administrou via WinRM |
| **WMI / DCOM** | 135 + alta | 4688 com pai `WmiPrvSE.exe` | `cmd`/`powershell` filhos de WmiPrvSE |
| **Tarefa agendada remota** | 135/445 | 4698 + 4624 tipo 3 | Tarefa criada remotamente |
| **Credencial explícita** | — | 4648 | Processo usando outra conta (ex.: `runas`, ferramentas de ataque) |
| **Kerberos** | 88 | 4768/4769/4771 | Muitos TGS (4769) para SPNs diferentes = Kerberoasting; 4769 com criptografia RC4 (0x17) fora do normal |
| **NTLM** | — | 4776; 4624 tipo 3 com *Authentication Package: NTLM* | Hash reutilizado (pass-the-hash): NTLM de conta de admin partindo de estação |
| **SSH (Linux)** | 22 | `auth.log`: "Accepted publickey/password" | Chave nova em `authorized_keys`, origem interna inesperada |

**Tipos de logon (4624):** 2 = teclado local, 3 = rede, 4 = batch, 5 = serviço, 7 = desbloqueio, 10 = RDP, 11 = cache.

## Passo 3 — Faça 3 perguntas para cada achado
1. **Quem?** Essa conta costuma logar aí?
2. **De onde?** Esse IP de origem costuma falar com esse destino?
3. **Quando?** Dentro do horário normal?

Duas respostas "não" → provável movimento lateral → **escale**.

## Passo 4 — Mapeie a "árvore"
Monte uma tabela (use planilha):

| Hora UTC | Origem | Destino | Conta | Protocolo | Evidência (ID do evento) |
|---|---|---|---|---|---|

Cada destino novo vira uma nova máquina para triar. Priorize: controlador de domínio, servidor de arquivos, backup, banco de dados.

## Passo 5 — Conter (com aprovação do N2)
- Desabilitar a conta usada e encerrar sessões (`logoff` / `query user`).
- Bloquear o IP de origem interno no firewall entre segmentos.
- Isolar as máquinas já tocadas.
- Se houver conta de domínio privilegiada envolvida, trate o AD como comprometido: troca de senhas em ordem de privilégio (veja `estrategia/prioridades-por-criticidade.md`).

## Atalhos úteis
```powershell
# Logons de rede (tipo 3) e RDP (tipo 10) nas últimas 24h
Get-WinEvent -FilterHashtable @{LogName='Security';Id=4624;StartTime=(Get-Date).AddDays(-1)} |
  Where-Object { $_.Properties[8].Value -in 3,10 } |
  Select TimeCreated,@{n='Conta';e={$_.Properties[5].Value}},@{n='Tipo';e={$_.Properties[8].Value}},@{n='IP';e={$_.Properties[18].Value}}
```
```bash
# Linux: quem entrou por SSH e de onde
grep "Accepted" /var/log/auth.log | awk '{print $1,$2,$3,$9,$11}' | tail -50
```
