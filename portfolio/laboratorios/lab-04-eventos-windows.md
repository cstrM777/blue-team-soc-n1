# Lab 04 — Eventos no Windows (4625, 4720, 4698) e persistência

**Objetivo:** gerar eventos conhecidos numa VM sua, achá-los no Event Viewer e com PowerShell, e reconhecer persistência.  **Tempo:** 1–2 h  **Nível:** ⭐⭐

> ⚠️ Só em VM Windows de laboratório, com snapshot. Veja [`AVISO.md`](../../AVISO.md). Os scripts `.ps1` ainda não foram validados em todas as versões do Windows: se algo falhar, anote a versão e abra uma *issue*.

## Preparação
- VM Windows (Lab 00), PowerShell como **Administrador**.
- Ligue a auditoria (veja `boas-praticas/logs-e-auditoria.md`):
  `auditpol /set /subcategory:"Logon" /success:enable /failure:enable`
  `auditpol /set /subcategory:"User Account Management" /success:enable /failure:enable`
  `auditpol /set /subcategory:"Process Creation" /success:enable`
  `auditpol /set /subcategory:"Other Object Access Events" /success:enable`

## Passo a passo
1. **Falhas de logon (4625):** na tela de bloqueio ou com `runas /user:teste cmd`, erre a senha 5 vezes.
2. **Conta criada (4720) e grupo (4732):** `net user svcteste "Lab#Senha-Longa-2026" /add` e `net localgroup administrators svcteste /add`.
3. **Tarefa agendada (4698):** `schtasks /create /tn "WindowsTelemetryLab" /tr "notepad.exe" /sc onlogon`.
4. **Procure no Event Viewer:** *Windows Logs → Security* → *Filter Current Log* → IDs `4625,4720,4732,4698`.
5. **Procure com script:** `.\scripts\windows\Eventos-Criticos.ps1` e `.\scripts\windows\Auditoria-Permissoes.ps1`.
6. **Triagem completa:** `.\scripts\windows\Triagem-Windows.ps1` e abra os itens de contas, tarefas e admins.
7. Confira **o horário em UTC**: abra um evento → *Details → XML View → `SystemTime`*.
8. **Limpeza (volte ao normal):** `schtasks /delete /tn "WindowsTelemetryLab" /f` · `net user svcteste /delete` (ou volte ao snapshot).

## Perguntas
1. Quantos 4625 e de qual conta? 2. Quem criou `svcteste` (campo *Subject*) e a que horas (UTC)? 3. A tarefa aparece em `Windows\System32\Tasks`? Qual o `<Author>`? 4. Que playbook você abriria para cada evento?

<details><summary>Gabarito</summary>

1. 5 (ou mais), conta `teste`; *Status* `0xC000006A` = senha errada.
2. Seu usuário de lab; hora no campo `SystemTime` do XML (UTC).
3. Sim, arquivo `WindowsTelemetryLab`; o `<Author>` é a sua conta.
4. 4625 → `playbooks/brute-force.md`; 4720/4732 → `playbooks/por-event-id.md` e `playbooks/persistencia.md`; 4698 → `playbooks/persistencia.md`.
</details>

## Entregável
Tabela com 4 linhas: ID do evento · hora UTC · conta · o que significa · playbook usado.
