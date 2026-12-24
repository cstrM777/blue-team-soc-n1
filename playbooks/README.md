# Playbooks

## Por tipo de alerta
| Playbook | Gatilho |
|---|---|
| [`brute-force.md`](brute-force.md) | Muitas falhas de logon (4625 / "Failed password") |
| [`phishing.md`](phishing.md) | E-mail suspeito reportado |
| [`malware-endpoint.md`](malware-endpoint.md) | Antivírus/EDR detectou malware |
| [`iis-webshell-rce.md`](iis-webshell-rce.md) | `w3wp.exe` criando shell, `.aspx` novo, requisições estranhas |
| [`ransomware-inicial.md`](ransomware-inicial.md) | Arquivos criptografados, nota de resgate |

## Por fase do ataque
| Playbook | Use quando |
|---|---|
| [`persistencia.md`](persistencia.md) | Achou conta/tarefa/serviço suspeito |
| [`movimento-lateral.md`](movimento-lateral.md) | Atacante pulando entre máquinas |
| [`exfiltracao-dados.md`](exfiltracao-dados.md) | Dados saindo da rede |
| [`limpeza-de-logs-evasao.md`](limpeza-de-logs-evasao.md) | Log apagado / antivírus desligado |

## Tabelas de consulta rápida
| Arquivo | Pergunta que responde |
|---|---|
| [`por-event-id.md`](por-event-id.md) | "Apareceu o Event ID X — e agora?" |
| [`por-porta-tcp.md`](por-porta-tcp.md) | "Tem conexão na porta X — é normal?" |

## Casos
[`casos/iisbleed-triagem-rapida.md`](casos/iisbleed-triagem-rapida.md) — material do autor, referência rápida.

> ⚠️ Material acadêmico, para ambientes controlados — ver [`../AVISO.md`](../AVISO.md).
