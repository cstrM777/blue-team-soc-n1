> **Material do próprio autor (triagem do laboratório IISBleed).** Mantido como referência rápida; o passo a passo expandido está em `../iis-webshell-rce.md`.

> ⚠️ Dois cuidados: (1) o campo *Logged* do Event Viewer mostra o horário **local** da máquina de análise — para UTC use *Details → XML → SystemTime*. (2) `Select-String " 400 "` também pega números dentro de outros campos do log; os scripts `IIS-Triagem.ps1` e `analisa_iis_logs.py` leem a coluna certa (`sc-status`).

# Playbook Rápido de Triagem DFIR — IIS & Windows (Caso IISBleed)

> **Objetivo:** Guia de consulta rápida para triagem forense em servidores Windows/IIS comprometidos, focado em localizar evidências estáticas, linha do tempo, persistência e exfiltração com agilidade.

---

## 1. Mapa de Artefatos na Coleta (`<coleta>\C\`)

* **Logs Web (IIS):** `inetpub\logs\LogFiles\W3SVC1\*.log`
* **Web Shell / Arquivos do Site:** `inetpub\wwwroot\`
* **Logs de Eventos (Processos, Contas, Tarefas):** `Windows\System32\winevt\Logs\` (`Security.evtx`, `Sysmon`, `TaskScheduler`)
* **Tarefas Agendadas (XML):** `Windows\System32\Tasks\`
* **Registro e Execução:** `Windows\AppCompat\Programs\Amcache.hve` e `Users\<usuario>\NTUSER.DAT`
* **Metadados de Arquivos Deletados / Tamanhos:** `$MFT` (na raiz de `C\`)

---

## 2. Atalhos Rápidos por Etapa da Investigação

| O que investigar | Onde ir / Ferramenta | Atalho rápido (O que procurar) |
| :--- | :--- | :--- |
| **1ª Requisição, Erros e RCE Web** | Notepad / PowerShell em `W3SVC1\*.log` | • **1º acesso:** primeira linha com o IP atacante (`2026-12-11 11:24:50`)<br>• **Contar HTTP 400:** `(Select-String " 400 " *.log).Count` (`12`)<br>• **1º RCE (HTTP 200):** `findstr /c:" 200 " *.log` (`2026-12-11 11:25:53`) |
| **Web Shell (Nome, Tamanho, Parâmetro)** | Explorer em `inetpub\wwwroot\` | • **Nome:** `shell.aspx`<br>• **Tamanho:** Botão direito > *Properties* > *Size* (em bytes)<br>• **Parâmetro:** Abrir no Notepad e ver `Request["c"]` (`c`) |
| **Compiladores e Pool IIS** | Event Viewer em `Security.evtx` (Filtro: **`4688`**) | • **Pool:** `Creator Subject -> Account Name` (`DefaultAppPool`)<br>• **Compiladores:** `Creator Process Name: w3wp.exe` criando **`vbc.exe`** (VB.NET) e **`csc.exe`** (C#)<br>• **Contagem:** Contar ocorrências do compilador no `4688` (`8`) |
| **Conta Local Criada** | Event Viewer em `Security.evtx` (Filtro: **`4720`**) | • **Nome da conta:** `New Account -> Account Name` (`svcbackup`)<br>• **Hora UTC:** Campo `Logged` em formato 24h (`2026-12-11 11:29:06`) |
| **Tarefa Agendada e Autor Divergente** | Explorer em `Windows\System32\Tasks\` | • **Nome da tarefa:** Arquivo criado na data do incidente (`WindowsTelemetry`)<br>• **Autor no XML:** Abrir no Notepad/WordPad > tag `<Author>` (`SOPRANOS\MAIL01$`) |
| **Escalonamento de Privilégios + Hash** | `Security.evtx` (**`4688`**) + Explorer | • **Ferramenta:** Olhar processos criados entre o 1º RCE (`11:25:53`) e a criação da conta como `SYSTEM` (`11:29:06`)<br>• **SHA-256:** Botão direito no `.exe` > *CRC SHA* > *SHA-256* (ou `certutil -hashfile arq.exe SHA256`) |
| **Exfiltração (`IP:porta` e Arquivo)** | `Security.evtx` (**`4688`**) + `$MFT` | • **Comando e Destino:** Olhar `Process Command Line` após `11:29:06` (compactação + envio para `IP:porta`)<br>• **Tamanho de arquivo apagado:** Gerar CSV com `MFTECmd.exe -f $MFT --csv .` e checar `FileSize` |

---

## 3. Comandos Rápidos de Apoio (PowerShell / CMD)

```powershell
# Contar requisições HTTP 400 nos logs do IIS
(Select-String " 400 " *.log).Count

# Listar requisições bem-sucedidas (HTTP 200)
findstr /c:" 200 " *.log

# Calcular SHA-256 de binário suspeito
certutil -hashfile caminho\do\binario.exe SHA256

# Exportar $MFT para CSV (Zimmerman Tools)
MFTECmd.exe -f C\$MFT --csv . --csvf mft.csv
```

---

## 4. Checklist Obrigatório para Relatório de Incidente

- [ ] **Linha do Tempo (UTC):** 1ª sondagem (`11:24:50`) → 1º RCE (`11:25:53`) → Escalonamento → Conta criada (`11:29:06`) → Tarefa agendada → Exfiltração.
- [ ] **Vetor e Vulnerabilidade:** Path Traversal + injeção ASP.NET/VBScript (`CVE-2026-142748` / NemesIIS) via `DefaultAppPool` (`w3wp.exe` → `vbc.exe` / `csc.exe`).
- [ ] **Persistência:** Web shell (`shell.aspx`, parâmetro `c`), conta local (`svcbackup`) e tarefa agendada (`WindowsTelemetry`, autor XML `SOPRANOS\MAIL01$`).
- [ ] **Indicadores de Comprometimento (IoCs):** IP de origem (`192.168.45.132`), `IP:porta` de exfiltração, nome original e SHA-256 do binário de escalonamento de privilégios.
