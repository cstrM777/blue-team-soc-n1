# Playbook por porta TCP/UDP — "tem conexão na porta X, é normal?"

Como usar: ache a porta na tabela, veja o risco e rode o comando de checagem. Regra geral: **porta aberta sem dono conhecido = investigar**.

Comandos base
```powershell
Get-NetTCPConnection | Select LocalPort,RemoteAddress,RemotePort,State,@{n='Proc';e={(Get-Process -Id $_.OwningProcess).Name}}
```
```bash
ss -tulpn          # o que está escutando e qual processo
ss -tnp            # conexões ativas
```

| Porta | Serviço | Por que o atacante gosta | Checar / Fazer |
|---|---|---|---|
| **21** | FTP | Senha em texto puro; exfiltração | Tem que estar mesmo aberta? Trocar por SFTP. Ver logins anônimos |
| **22** | SSH | Brute force; túnel | `lastb`, `Accepted` no auth.log; restringir por IP; só chave; fail2ban |
| **23** | Telnet | Sem criptografia; botnets | Desativar. Qualquer acesso = incidente |
| **25** | SMTP | Spam/relay, exfiltração | Servidor comum não deve falar 25 para a internet |
| **53** | DNS | Túnel DNS, C2 | Muitas consultas longas/aleatórias para um domínio; volume anômalo |
| **80/443** | HTTP(S) | Web shell, C2 "escondido" em tráfego normal | Processo de origem (navegador? `powershell`?); `w3wp.exe` iniciando processos |
| **88** | Kerberos | Roubo de tickets | Volume de 4769 |
| **123** | NTP | Amplificação DDoS | Só deve falar com servidores NTP conhecidos |
| **135** | RPC/DCOM | Execução remota (WMI) | Só entre máquinas de gestão |
| **137-139** | NetBIOS | Enumeração, legado | Desativar NetBIOS/LLMNR |
| **389/636** | LDAP/LDAPS | Enumeração do AD (BloodHound) | Muitas consultas LDAP de uma estação |
| **445** | SMB | Ransomware, movimento lateral, EternalBlue | Nunca expor à internet; SMBv1 desligado; 5140/5145 |
| **1433 / 3306 / 5432 / 1521** | SQL Server / MySQL / Postgres / Oracle | Dump de banco | Origem deve ser só a aplicação; ver consultas gigantes |
| **3389** | RDP | Brute force, BlueKeep, acesso inicial | Nunca na internet; VPN + MFA; 4625/4624 tipo 10 |
| **5985/5986** | WinRM | Execução remota PowerShell | Só de estações de admin; processo `wsmprovhost.exe` |
| **5900** | VNC | Acesso remoto sem login forte | Fechar |
| **8080 / 8443 / 8888** | Web alternativo | Painéis admin, proxies, C2 | Quem está escutando? |
| **4444 / 1337 / 31337 / 9001** | Típicas de shell reverso / C2 | Muito usadas por ferramentas de ataque | Qualquer conexão de saída → investigar processo e isolar |
| **Portas altas aleatórias (>49152) de saída** | — | Beacon/C2 | Conexão repetida em intervalo regular (beacon): veja `periodicidade` abaixo |

## Cinco perguntas para qualquer conexão suspeita
1. **Qual processo?** (nome, caminho, assinatura digital, pai)
2. **Para quem?** (reputação do IP: AbuseIPDB, VirusTotal, GreyNoise; geolocalização)
3. **Desde quando?** (`Get-NetTCPConnection` não mostra, use Sysmon 3 / firewall log / NetFlow)
4. **Quanto dado saiu?** (bytes enviados vs recebidos)
5. **É periódica?** (de X em X segundos = beacon)

## Procurar beacon (periodicidade) — truque simples
Exporte as conexões de saída com horário, ordene por destino e veja se o intervalo é quase constante (ex.: a cada 60s ±2s). Ferramentas: Wireshark (Statistics → Conversations), Zeek (`conn.log`), RITA.

## Quando escalar
- Porta de administração (22, 3389, 5985) aberta para a internet.
- Conexão de saída para porta de C2 típica.
- Processo desconhecido escutando porta nova.
- Muitas conexões a portas diferentes do mesmo IP (varredura) vindo de **dentro** da rede.
