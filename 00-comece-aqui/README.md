# Comece aqui (iniciante em SOC N1)

## Em 5 minutos
1. Leia `../estrategia/prioridades-por-criticidade.md` — **o que fazer primeiro**.
2. Tenha à mão `../playbooks/por-event-id.md` e `../playbooks/por-porta-tcp.md` — **tabelas de consulta**.
3. Teste um script de triagem em uma VM sua: `../scripts/linux/triagem_linux.sh` ou `../scripts/windows/Triagem-Windows.ps1`.

## Trilha de estudo (4 semanas)
| Semana | Foco | Faça |
|---|---|---|
| 1 | Logs e eventos | Leia `deteccoes/eventos-chave.md`; ligue auditoria (`boas-praticas/logs-e-auditoria.md`); gere 4625/4624 de propósito na sua VM |
| 2 | Playbooks de alerta | `brute-force`, `phishing`, `malware-endpoint`; simule cada um e escreva as notas |
| 3 | Caso completo | Treine com `exemplos/iis_log_exemplo_FICTICIO.log` + `scripts/python/analisa_iis_logs.py`; refaça o `playbooks/iis-webshell-rce.md` |
| 4 | Relatório e portfolio | Preencha `templates/relatorio-incidente.md`; publique em `portfolio/` |

## Glossário (linguagem simples)
| Termo | Significa |
|---|---|
| **SOC** | Centro que monitora e responde a ataques. N1 = triagem, N2 = investigação, N3 = especialista |
| **Alerta / falso positivo** | Aviso de possível ataque / aviso que era normal |
| **IoC** | "Pista" de ataque: IP, hash, nome de arquivo, conta |
| **TTP** | Táticas, técnicas e procedimentos do atacante |
| **CVE** | Número público de uma vulnerabilidade |
| **RCE** | Executar comando à distância no servidor |
| **Web shell** | Arquivo no site que o atacante usa como "controle remoto" |
| **Persistência** | Jeito de o atacante voltar depois |
| **Movimento lateral** | Pular de uma máquina para outra |
| **Exfiltração** | Tirar dados da rede |
| **Hash (SHA-256)** | "Impressão digital" de um arquivo |
| **Beacon / C2** | Máquina infectada "ligando para casa" em intervalos regulares |
| **SIEM / EDR** | Central de logs / agente de proteção no computador |
| **UTC** | Horário universal; use sempre nos relatórios |
| **Pass-the-hash** | Usar o hash da senha roubado, sem saber a senha |
| **Privilege escalation** | Ganhar mais permissão (de usuário comum a SYSTEM/root) |

## Regras de ouro do N1
1. **Colete antes de mexer.** 2. **Anote tudo (UTC).** 3. **Dúvida → escale.** 4. **Não apague nada (desabilite).** 5. **Hash em toda evidência.**

## Aviso
Use scripts e técnicas **só em ambientes seus ou autorizados**.
