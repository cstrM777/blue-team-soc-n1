# Portfólio — pratique e mostre o que você sabe

Aqui você **pratica em laboratório** (VMs suas, isoladas) e **monta o seu portfólio** com o que produzir.

> ⚠️ **Uso acadêmico, em ambiente controlado.** Nunca pratique em redes de terceiros ou de produção. Leia [`../AVISO.md`](../AVISO.md).

## Caminho sugerido (do mais fácil ao mais completo)
| # | Laboratório | Nível | Tempo | O que você aprende |
|---|---|---|---|---|
| 00 | [Montar o laboratório seguro](laboratorios/lab-00-ambiente.md) | ⭐ | 1–2 h | VMs isoladas, snapshots, regras de segurança |
| 01 | [Triagem em Linux](laboratorios/lab-01-triagem-linux.md) | ⭐ | 1 h | Coletar evidências e achar uma conta/cron "plantados" |
| 02 | [Brute force SSH](laboratorios/lab-02-bruteforce-ssh.md) | ⭐ | 1 h | Ler `auth.log`, ranquear IPs, bloquear (modo teste) |
| 03 | [Logs do IIS (caso fictício)](laboratorios/lab-03-logs-iis.md) | ⭐⭐ | 1–2 h | Achar 1ª sondagem, 1º RCE, web shell, linha do tempo |
| 04 | [Eventos no Windows](laboratorios/lab-04-eventos-windows.md) | ⭐⭐ | 1–2 h | 4625, 4720, 4698 e caça de persistência |
| 05 | [Rede: portas e conexões](laboratorios/lab-05-portas-e-conexoes.md) | ⭐⭐ | 1 h | Descobrir portas abertas e processos "dono" |
| 06 | [Hash e criptografia de evidências](laboratorios/lab-06-hash-e-cripto.md) | ⭐ | 45 min | Integridade, cadeia de custódia, cifrar/decifrar |
| 07 | [Projeto final: relatório de incidente](laboratorios/lab-07-projeto-final.md) | ⭐⭐⭐ | 3–4 h | Unir tudo num caso publicável |

## Meu progresso (copie para o seu repositório e marque)
- [ ] Lab 00 · [ ] Lab 01 · [ ] Lab 02 · [x] Lab 03 · [ ] Lab 04 · [ ] Lab 05 · [ ] Lab 06 · [ ] Lab 07

## O que publicar no seu portfólio
Veja [`como-montar-portfolio.md`](como-montar-portfolio.md). Modelos: [`casos/modelo/modelo-caso.md`](casos/modelo/modelo-caso.md) · exemplo: [`casos/modelo/caso-iisbleed.md`](casos/modelo/caso-iisbleed.md).

## Regras para todo laboratório
1. VM com **snapshot** antes de começar; rede **host-only/interna**.
2. Dados **fictícios**; nada da empresa/faculdade.
3. Anote **em UTC** e guarde prints.
4. Cada lab termina com um **entregável** (arquivo curto) que vai para o portfólio.
