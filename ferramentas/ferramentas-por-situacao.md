# Ferramentas gratuitas por situação (N1/N2)

| Preciso... | Ferramenta | Nível | Observação |
|---|---|---|---|
| Ver processos, conexões e autoruns no Windows | **Sysinternals**: Process Explorer, TCPView, Autoruns, Sysmon | Fácil | Aba *Verify Signatures*; esconda entradas Microsoft no Autoruns |
| Ler `.evtx` offline e caçar rápido | **Chainsaw**, **Hayabusa** (regras Sigma prontas) | Fácil/Médio | Hayabusa gera linha do tempo CSV |
| Converter evtx / MFT / Prefetch em CSV | **Eric Zimmerman Tools**: EvtxECmd, MFTECmd, PECmd, AmcacheParser | Médio | Abra o CSV no **Timeline Explorer** |
| Coletar artefatos de forma padronizada | **KAPE**, **Velociraptor**, **Triagem-Windows.ps1** (este kit) | Médio | Sempre registrar hash |
| Analisar logs web | `analisa_iis_logs.py`, `top_ips_logs.sh`, **GoAccess** | Fácil | |
| Decodificar / limpar dados (base64, URL, hex) | **CyberChef** | Fácil | Use offline para dados sensíveis |
| Reputação de IP, domínio, hash, URL | **VirusTotal**, **AbuseIPDB**, **GreyNoise**, **urlscan.io**, **AlienVault OTX** | Fácil | Não envie arquivo confidencial ao VT; consulte só o hash |
| Analisar tráfego | **Wireshark**, **Zeek**, **RITA** (beacon) | Médio | Filtros: `ip.addr==X`, `tcp.port==4444` |
| Escanear portas **na sua rede** | **nmap** (`nmap -sV -T3 alvo`), `scan_portas.sh` | Fácil | Só com autorização |
| SIEM/monitoramento open source | **Wazuh**, **Security Onion**, **Elastic**, **Graylog** | Médio | Wazuh = bom começo |
| Regras de detecção portáveis | **Sigma** + `sigma-cli` | Médio | Converte para Splunk/Elastic/KQL |
| Mapear táticas do atacante | **MITRE ATT&CK Navigator** | Fácil | |
| Simular técnicas em lab (para testar alertas) | **Atomic Red Team** | Médio | Só em VM sua |
| Memória | **Volatility 3** | Avançado | N2/N3 |
| Verificar integridade/rootkit Linux | `rkhunter`, `chkrootkit`, **AIDE** | Fácil/Médio | |
| Auditar hardening | **Lynis** (Linux), **CIS-CAT**, **HardeningKitty** (Windows) | Fácil | |
| Verificar vulnerabilidades | **OpenVAS/Greenbone**, **Nessus Essentials**, **Trivy** (containers) | Médio | |
| Anotar caso | **Obsidian**, **CherryTree**, **TheHive** | Fácil | Anote em UTC |
| Cofre de senhas | **KeePassXC**, **Bitwarden** | Fácil | Senhas únicas e longas |
| Criptografar evidências | `cripto_arquivo.sh`, `Cripto-Arquivo.ps1`, **7-Zip (AES-256)**, **GPG** | Fácil | Guardar senha separada |

## Comandos que todo N1 deve saber de cabeça
```text
Windows:  whoami /all · quser · netstat -ano · tasklist /v · schtasks /query /fo LIST /v
          net user · net localgroup administrators · Get-WinEvent · certutil -hashfile arq SHA256
Linux:    w · last · lastb · ss -tulpn · ps auxfww · crontab -l · journalctl -xe · sha256sum
```
