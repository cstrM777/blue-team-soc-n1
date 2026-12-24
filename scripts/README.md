# Scripts — guia rápido

Todos são **somente leitura**, exceto os marcados ⚠️ (que mudam algo e têm **modo teste** por padrão).
Uso autorizado apenas. Rode primeiro numa VM sua.

## Quando usar cada um
| Situação | Linux | Windows | Python |
|---|---|---|---|
| **Algo estranho — coletar tudo** | `triagem_linux.sh` | `Triagem-Windows.ps1` | — |
| **Salvar logs antes que apaguem** | `preservar_logs.sh` | `Preservar-Logs.ps1` | — |
| **Que portas estão abertas?** | `scan_portas.sh <ip>` | `Scan-Portas.ps1 -Alvo <ip>` | — |
| **Quem está conectado / falando com quem?** | `conexoes_ativas.sh` | `Conexoes-Ativas.ps1` | — |
| **Permissões e configurações perigosas** | `permissoes_perigosas.sh` | `Auditoria-Permissoes.ps1` | — |
| **Contas e admins** | `auditoria_contas_linux.sh` | `Auditoria-Contas.ps1` | — |
| **Eventos críticos** | — | `Eventos-Criticos.ps1` | — |
| **Brute force SSH** | `bruteforce_ssh.sh`, `top_ips_logs.sh auth` | — | — |
| **Ranking de IPs em logs** | `top_ips_logs.sh` | — | — |
| **Hash / integridade** | `hash_arquivos.sh` | `Hash-Arquivos.ps1` | `hashes_pasta.py` |
| **Criptografar / descriptografar evidência** | `cripto_arquivo.sh` | `Cripto-Arquivo.ps1` | — |
| **Procurar IOCs em logs** | `buscar_ioc.sh iocs.txt pasta` | — | — |
| **Servidor IIS comprometido** | — | `IIS-Triagem.ps1` | `analisa_iis_logs.py` |
| ⚠️ **Bloquear IP** | `bloquear_ip.sh` (teste por padrão) | — | — |
| ⚠️ **Isolar host** | — | `Isolar-Host.ps1` (teste por padrão) | — |

## Status de testes
| Grupo | Status |
|---|---|
| Bash (`*.sh`) | Passam no ShellCheck; `scan_portas`, `hash_arquivos`, `cripto_arquivo` (cifra → decifra → igual), `top_ips_logs`, `buscar_ioc`, `bloquear_ip` (modo teste) testados no Linux. `conexoes_ativas.sh` e `preservar_logs.sh` **não** foram executados de ponta a ponta (o ambiente de teste não tinha `ss`) |
| Python | `analisa_iis_logs.py` e `hashes_pasta.py` testados com log fictício (`exemplos/`) |
| PowerShell (`*.ps1`) | **Escritos com cuidado, mas NÃO executados** (sem Windows/PowerShell no ambiente de criação). Teste numa VM Windows antes de usar em produção e corrija o que aparecer — abra uma issue/PR |

## Dicas
- PowerShell bloqueado? `powershell -ExecutionPolicy Bypass -File .\script.ps1` (só em máquina que você administra).
- Salve a saída com data/hora e **hash** (`boas-praticas/evidencias-e-cadeia-de-custodia.md`).
- Os `.ps1` têm BOM UTF-8 para acentos funcionarem no Windows PowerShell 5.1.
