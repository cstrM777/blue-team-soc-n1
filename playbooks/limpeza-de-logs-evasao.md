# Playbook – Atacante cobrindo rastros (log apagado / antivírus desligado)

**Objetivo:** ser mais rápido que quem apaga. A defesa é **antecipar** (enviar logs para fora da máquina) e **reagir** (copiar o que sobrou).

## Sinais
- Security **1102** / System **104** (log limpo).
- `wevtutil cl`, `Clear-EventLog`, `Remove-Item ...\Logs` em 4688/Sysmon 1.
- Defender **5001/5007**, serviço de EDR/antivírus parado (7036), `Set-MpPreference -Disable...`.
- Arquivos apagados logo após uso (Sysmon 23, `$MFT` com `InUse=False`).
- Buraco de horas sem eventos em máquina muito ativa.
- Linux: `history -c`, `unset HISTFILE`, `> /var/log/auth.log`, `shred`.

## O que fazer (nessa ordem)
1. **Copie agora** o que restar: `scripts/windows/Preservar-Logs.ps1` / `scripts/linux/preservar_logs.sh`.
2. Procure a **cópia externa**: SIEM, Windows Event Forwarding, syslog remoto, backup. O que foi enviado antes da limpeza **ainda existe lá**.
3. Veja *quem* limpou (campo *Subject* do 1102) e o horário → tudo **antes** disso é o que o atacante queria esconder.
4. Procure evidência alternativa que o atacante esquece:
   | Fonte | Caminho |
   |---|---|
   | Logs do IIS | `inetpub\logs\LogFiles` |
   | Prefetch (o que executou) | `Windows\Prefetch\*.pf` |
   | Amcache | `Windows\AppCompat\Programs\Amcache.hve` |
   | Tarefas | `Windows\System32\Tasks` |
   | `$MFT` / USN Journal | raiz do disco |
   | Registro (NTUSER.DAT, UserAssist) | `Users\<user>\NTUSER.DAT` |
   | Firewall/proxy/DNS | equipamentos de rede |
5. Escale ao N2 como **evasão de defesa** (alta severidade).

## Como se antecipar (recomendar à TI)
- Encaminhar eventos para um coletor (WEF, Wazuh, Splunk, Elastic).
- Aumentar tamanho dos logs (Security ≥ 1 GB) e reter ao menos 90 dias.
- Ligar auditoria de processo com linha de comando e PowerShell Script Block Logging.
- Alerta imediato para 1102/104.
