# Playbook – IIS comprometido (web shell / RCE) — caso IISBleed / NemesIIS

**Quando usar:** alerta de `w3wp.exe` criando `cmd.exe`, `csc.exe`, `vbc.exe` ou `powershell.exe`; arquivo `.aspx` novo em `wwwroot`; requisições estranhas no log do IIS; conta ou tarefa nova num servidor web.

**Regra de ouro:** o atacante apaga rastro rápido. Por isso a ordem é **(1) guardar o que some, (2) conter, (3) investigar**.

> Contexto do caso: CVE-2026-142748 ("NemesIIS"), RCE sem login no ASP.NET clássico (.NET Framework) sob IIS. Fontes e cuidados no fim deste arquivo.

---

## Passo 0 — Primeiros 10 minutos (não pule)

| # | Ação | Como (simples) |
|---|---|---|
| 0.1 | Anote hora de início e quem avisou | Bloco de notas, sempre em UTC |
| 0.2 | **Copie os logs que o atacante pode apagar** | `scripts/windows/Preservar-Logs.ps1` (evtx + IIS) |
| 0.3 | Capture o que está na memória (processos, conexões, sessões) | `scripts/windows/Triagem-Windows.ps1` |
| 0.4 | Avise o N2/responsável de incidentes | Use `templates/passagem-de-turno.md` |
| 0.5 | **Isolar** o servidor (só depois de 0.2 e 0.3) | `scripts/windows/Isolar-Host.ps1` (modo teste por padrão) ou isolar pelo EDR |

> Por que essa ordem: isolar antes de coletar pode derrubar conexões e processos que são evidência. Desligar a máquina **apaga a memória** — não desligue.

---

## Passo 1 — Achar a primeira requisição do atacante

Onde: `inetpub\logs\LogFiles\W3SVC1\*.log` (horário **UTC**).

Rápido: `python3 scripts/python/analisa_iis_logs.py <pasta-dos-logs>`
ou `scripts/windows/IIS-Triagem.ps1 -Coleta <pasta>`.

Procure:
- Primeiro IP que aparece fazendo muitos 400/404/500 seguidos (sondagem).
- **Primeiro 200** do mesmo IP em URL suspeita (provável 1º RCE).
- Padrões do NemesIIS nas URLs: `(S(` ou `(X(` no começo do caminho, `/.../`, `%E2%80%9C`, `%E2%80%9D`, `%E2%80%A8`, `WinSxS`, `aspnet_webadmin`.
- Status **não** prova nada: 404/500 também pode ter sido exploração bem-sucedida.

Anote: **IP, 1ª hora, 1º 200, quantidade de 400**.

## Passo 2 — Web shell

1. Liste `.aspx/.ashx/.asmx/.config` criados ou alterados desde a 1ª requisição (`IIS-Triagem.ps1` já faz).
2. Locais clássicos: `wwwroot\`, `aspnet_client\`, `App_Start\`, `Config\`, `system_web\`. Nomes tipo `_vti_xxxxxx.aspx` merecem atenção.
3. Abra no Bloco de notas (não execute!) e veja como ele recebe comando: `Request["c"]`, `Request.Form`, `Request.QueryString`.
4. Anote: **nome, tamanho em bytes, parâmetro, SHA-256**.
5. **Não apague ainda.** Copie para pasta de evidências e só remova quando o N2 liberar.

## Passo 3 — O que o atacante executou (Security 4688)

Pré-requisito: auditoria "Process Creation" + "Include command line" ligadas. Se não estiver, a evidência pode não existir (anote isso no relatório).

1. Filtre o Event ID **4688** a partir da hora do 1º RCE.
2. Procure `Creator Process Name = ...\w3wp.exe` → filhos: `csc.exe`, `vbc.exe` (compilação do código injetado), `cmd.exe`, `powershell.exe`.
3. Conte os compiladores (`vbc.exe`/`csc.exe`) → sinal de quantas vezes o exploit rodou.
4. A conta do pool (ex.: `DefaultAppPool`) aparece em *Creator Subject → Account Name*.
5. Sequência típica de reconhecimento: `whoami`, `ipconfig`, `tasklist`, `netstat -ano`, `net user`, `route print`. Saída em `C:\Windows\Temp\o_*.txt` já foi vista em campanhas reais.
6. Entre o 1º RCE e a criação de conta como SYSTEM aparece o **binário de escalonamento de privilégio**: pegue nome, caminho e `SHA-256`.

> **Horário:** no Event Viewer o campo *Logged* usa o fuso da **máquina que você está usando**. Para UTC exato: aba *Details → XML View → `SystemTime`*. O script já converte.

## Passo 4 — Persistência (procure sempre os três)

| Persistência | Evento | Onde olhar |
|---|---|---|
| Conta local | 4720 (criada), 4722, 4732 (entrou em Administrators) | Security.evtx |
| Tarefa agendada | 4698; arquivos em `Windows\System32\Tasks\` | Tag `<Author>` e `<Command>` no XML. Autor divergente (ex.: conta de máquina de outro host) é suspeito |
| Serviço | 7045 / 4697 | System.evtx / Security.evtx |
| Chave de máquina do ASP.NET | leitura de `web.config` / `machineKey` | Veja "Depois do patch" |
| Outras | Run keys, pasta Startup | `Triagem-Windows.ps1` |

## Passo 5 — Exfiltração

1. 4688 depois da criação da conta: procure compactadores (`7z`, `rar`, `tar`, `Compress-Archive`) e envio (`curl`, `certutil`, `bitsadmin`, `Invoke-WebRequest`, `ftp`, `scp`, `nc`) com `IP:porta`.
2. Conexões de saída: `Conexoes-Ativas.ps1`.
3. Arquivos apagados e tamanhos: `MFTECmd.exe -f '$MFT' --csv .` e abra no **Timeline Explorer**; filtre por `FileSize` e por data.

## Passo 6 — Escalar ao N2 com este pacote
- Linha do tempo UTC (use o CSV gerado pelo script).
- IOCs: IP de origem, `IP:porta` de exfiltração, nome/SHA-256 do web shell e do binário de privilégio.
- Contas, tarefas, serviços criados.
- O que **já foi feito** (isolou? bloqueou IP?) e a que horas.

## Depois do patch (decisão do N2/TI, mas o N1 deve lembrar)
- Aplicar a atualização do .NET Framework e **reiniciar o servidor** (reciclar pool não basta).
- Trocar as **machineKeys** do ASP.NET, credenciais do pool, senhas de contas locais e segredos em `web.config`.
- Se o servidor ficou exposto sem patch: tratar como comprometido e preferir reconstruir de backup limpo.
- Windows Server 2012/2012 R2 podem não ter correção: planejar migração e restringir acesso (VPN/WAF).

---

## Resumo visual da linha do tempo (exemplo do caso)

```
11:24:50  1ª sondagem (IP 192.168.45.132)
11:25:53  1º 200 → provável RCE
          w3wp.exe → vbc.exe / csc.exe (x8)
          (escalonamento de privilégio)
11:29:06  Conta svcbackup criada (4720)
          Tarefa WindowsTelemetry
          Compactação + envio para IP:porta
```

## Fontes (consultadas em 18/12/2026; dado muito recente — confirme no aviso oficial da Microsoft e no CISA KEV)
- Huntress — https://huntress.com/blog/nemesiis-exploitation-iis-aspnet
- Picus Security — https://www.picussecurity.com/resource/blog/cve-2026-142748-nemesiis-asp-net-unauthenticated-rce-explained
