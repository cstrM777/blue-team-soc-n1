# CVEs importantes para o N1 — o que é, como achar, o que fazer

> Escrito para estudo. **Versões e patches: confirme sempre no aviso oficial do fabricante e no NVD** (podem mudar). Itens marcados 🔥 foram muito explorados na prática.

## Windows / IIS / Exchange

| CVE | Nome | O que é (simples) | Como detectar | O que fazer |
|---|---|---|---|---|
| **CVE-2026-142748** 🔥 | NemesIIS | RCE sem login no ASP.NET clássico (.NET Framework) sob IIS, com uma requisição HTTP | Log IIS: `(S(`/`(X(` no caminho, `/.../`, `%E2%80%9C`, `%E2%80%A8`, `WinSxS`; `w3wp.exe` → `vbc.exe`/`csc.exe`/`cmd.exe`; `_vti_*.aspx` | Atualização do .NET Framework de dez/2026 + **reiniciar**; trocar machineKey; WAF/VPN como paliativo; 2012/2012 R2 podem estar sem correção. Ver `playbooks/iis-webshell-rce.md` |
| **CVE-2017-0144** 🔥 | EternalBlue (MS17-010) | RCE no SMBv1 | Porta 445 aberta; 4624 tipo 3 anônimo; `nmap --script smb-vuln-ms17-010` (só em rede sua) | Patch MS17-010, **desligar SMBv1**, bloquear 445 na borda |
| **CVE-2019-0708** | BlueKeep | RCE no RDP antigo (Win7/2008) | Porta 3389 em sistema antigo | Patch/retirar sistema, NLA ligado, RDP só por VPN |
| **CVE-2020-1472** 🔥 | Zerologon | Controlador de domínio aceita autenticação falsa no Netlogon → domínio inteiro | Eventos 5827–5831 (System) no DC | Patches de ago/2020 e modo "enforcement"; auditar DCs |
| **CVE-2021-34527** 🔥 | PrintNightmare | Print Spooler permite execução como SYSTEM | Spooler rodando em servidor; 808/7045 relacionados | **Desativar Spooler** onde não há impressão (DC, servidores); patch |
| **CVE-2021-26855 + 26857/26858/27065** 🔥 | ProxyLogon (Exchange) | Exchange exposto → web shell | Web shell `.aspx` em `aspnet_client`, `FrontEnd\HttpProxy\owa\auth`; `w3wp.exe`/`UMWorkerProcess` criando cmd | Patch do Exchange, script de verificação da Microsoft, caçar web shell, trocar credenciais |
| **CVE-2021-34473 e relacionadas** | ProxyShell (Exchange) | Cadeia semelhante, também entrega web shell | `autodiscover` com `powershell`/`mapi` estranhos no log IIS | Mesmo acima |
| **CVE-2022-30190** | Follina (MSDT) | Documento do Office abre `msdt.exe` e executa comando | 4688: `msdt.exe` filho de Office | Patch; desativar protocolo MSDT; bloquear anexos |
| **CVE-2023-23397** | Outlook NTLM leak | E-mail com lembrete força autenticação SMB → vaza hash | Tráfego 445 de saída para IP externo | Patch; bloquear 445/139 de saída |
| **CVE-2024-4577** | PHP-CGI (Windows) | Injeção de argumentos em PHP-CGI → RCE | Log web com `%AD` e `-d` em query | Atualizar PHP (≥8.3.8 / 8.2.20 / 8.1.29), sair de CGI |

## Linux / Aplicações

| CVE | Nome | O que é | Como detectar | O que fazer |
|---|---|---|---|---|
| **CVE-2021-44228** 🔥 | Log4Shell | Log4j executa código ao registrar texto `${jndi:...}` | `grep -r '\${jndi:' /var/log` ; saída para LDAP/RMI estranha | Atualizar Log4j (2.17.1+), remover classe JndiLookup, bloquear saída |
| **CVE-2022-22965** | Spring4Shell | RCE em apps Spring (Java 9+) | Requisições com `class.module.classLoader` | Atualizar Spring Framework, WAF |
| **CVE-2014-6271** | Shellshock | Bash executa código em variáveis | User-Agent com `() { :;};` em log CGI | Atualizar bash, desativar CGI antigo |
| **CVE-2021-3156** | Baron Samedit (sudo) | Usuário comum vira root | `sudo -V`; sudoedit com `\` | Atualizar sudo (≥1.9.5p2) |
| **CVE-2021-4034** | PwnKit (pkexec) | Usuário comum vira root | `pkexec` com argumentos vazios em auditd | Atualizar polkit; em emergência `chmod 0755 /usr/bin/pkexec` |
| **CVE-2024-6387** | regreSSHion (OpenSSH) | Condição de corrida no sshd | Muitas conexões SSH falhas "LoginGraceTime" | Atualizar OpenSSH (9.8p1+), `LoginGraceTime 0` como paliativo |
| **CVE-2024-3094** | Backdoor no xz/liblzma | Pacote adulterado em versões 5.6.0/5.6.1 | `xz --version` | Reverter para versão anterior segura, seguir aviso da distro |
| **CVE-2017-5638** | Apache Struts | RCE por cabeçalho Content-Type | Content-Type com `%{` / `ognl` | Atualizar Struts |

## Appliances / transferência de arquivos

| CVE | Nome | O que é | Como detectar | O que fazer |
|---|---|---|---|---|
| **CVE-2023-34362** 🔥 | MOVEit Transfer | SQL injection → web shell (`human2.aspx`) | Arquivo `human2.aspx` em `wwwroot`; sessão suspeita | Patch, caçar web shell, trocar chaves |
| **CVE-2023-4966** 🔥 | Citrix Bleed | Vazamento de token de sessão | Sessões válidas de IP estranho | Patch **e encerrar todas as sessões** |
| **CVE-2024-3400** | PAN-OS GlobalProtect | Injeção de comando no firewall | Arquivos estranhos em `/var/appweb/...` (veja aviso do fabricante) | Patch + verificação oficial |

## Padrão de ação (vale para todas)
1. Confirmar se o produto/versão existe no seu ambiente.
2. Ver se está exposto + se há exploração ativa (KEV).
3. Procurar assinatura nos logs **desde a data de divulgação**.
4. Aplicar patch → verificar versão → reiniciar se necessário.
5. Se estava exposto antes do patch: **assumir comprometimento possível** → web shell, contas, tarefas, credenciais/chaves.

## Busca simples nos logs (exemplos)
```bash
grep -rEi '\$\{jndi:|\(\)\s*\{' /var/log/ 2>/dev/null | head      # Log4Shell / Shellshock
grep -E '\(S\(|\(X\(|/\.\.\./|%E2%80%9C|%E2%80%A8' access.log        # padrões NemesIIS
```
