# Detecções

| Arquivo | Conteúdo |
|---|---|
| [`eventos-chave.md`](eventos-chave.md) | Event IDs (Windows), Sysmon e logs Linux que todo N1 deve conhecer + 10 ideias de detecção |
| [`sigma/`](sigma/) | Regras Sigma de exemplo (formato aberto, convertível para Splunk, Elastic, KQL com `sigma-cli`) |

## Regras Sigma incluídas
| Regra | Pega |
|---|---|
| `w3wp-inicia-shell.yml` | Servidor IIS criando cmd/powershell/csc/vbc (web shell / RCE) |
| `conta-local-criada.yml` | Evento 4720 |
| `tarefa-agendada-criada.yml` | Evento 4698 |
| `log-seguranca-apagado.yml` | Eventos 1102 / 104 |
| `ssh-muitas-falhas-linux.yml` | Conceito de brute force SSH (a contagem fica no SIEM) |

## Como testar uma regra (laboratório)
1. Gere o evento na sua VM (ex.: `net user teste Senha!123456 /add` gera 4720; apague a conta depois).
2. Confirme no Event Viewer / `Eventos-Criticos.ps1`.
3. Converta a regra para o seu SIEM e verifique se alerta.
4. Anote falsos positivos e ajuste.

> ⚠️ Material acadêmico, para ambientes controlados — ver [`../AVISO.md`](../AVISO.md).
