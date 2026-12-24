# 🛡️ Blue Team SOC N1 — Kit Defensivo para Iniciantes

Playbooks, scripts, checklists, regras de detecção e **laboratórios guiados** para quem está começando em SOC (N1/N2). Linguagem simples, foco no dia a dia da equipe de defesa.

![License: MIT](https://img.shields.io/badge/license-MIT-green)
![Uso](https://img.shields.io/badge/uso-acad%C3%AAmico%20%2F%20laborat%C3%B3rio-orange)
![N%C3%ADvel](https://img.shields.io/badge/n%C3%ADvel-SOC%20N1%2FN2-blue)

> ## ⚠️ AVISO IMPORTANTE
> **Scripts e códigos deste repositório são para uso ACADÊMICO, em AMBIENTES CONTROLADOS** (VMs de laboratório isoladas ou sistemas que você administra/tem autorização por escrito para analisar). Não use em produção nem em redes de terceiros. Leia o [`AVISO.md`](AVISO.md).

---

## 🚀 Por onde começar

| Quero... | Vá para |
|---|---|
| Aprender do zero | [`00-comece-aqui/`](00-comece-aqui/README.md) |
| **Praticar em laboratório** | [`portfolio/laboratorios/`](portfolio/laboratorios/README.md) |
| Responder a um incidente agora | [`estrategia/prioridades-por-criticidade.md`](estrategia/prioridades-por-criticidade.md) e [`checklists/resposta-incidente-30min.md`](checklists/resposta-incidente-30min.md) |
| Saber o que fazer por Event ID / porta | [`playbooks/por-event-id.md`](playbooks/por-event-id.md) · [`playbooks/por-porta-tcp.md`](playbooks/por-porta-tcp.md) |
| Rodar um script | [`scripts/README.md`](scripts/README.md) |

## 🗂️ Estrutura

| Pasta | O que tem |
|---|---|
| [`00-comece-aqui/`](00-comece-aqui/README.md) | Trilha de 4 semanas e glossário |
| [`estrategia/`](estrategia/README.md) | Estratégia defensiva em fases e prioridades por criticidade (P0→P7) |
| [`playbooks/`](playbooks/README.md) | Passo a passo por tipo de alerta, Event ID e porta |
| [`checklists/`](checklists/README.md) | Triagem, resposta, evidências, hardening |
| [`deteccoes/`](deteccoes/README.md) | Event IDs importantes e regras Sigma de exemplo |
| [`ferramentas/`](ferramentas/README.md) | Ferramentas gratuitas por categoria e por situação |
| [`scripts/`](scripts/README.md) | Linux (Bash), Windows (PowerShell) e Python |
| [`ataque-vs-defesa/`](ataque-vs-defesa/ataque-vs-defesa.md) | Como o atacante age × onde aparece no log × defesa (MITRE ATT&CK) |
| [`cves/`](cves/como-tratar-uma-cve.md) | Como tratar CVEs + catálogo comentado |
| [`boas-praticas/`](boas-praticas/) | Logs, evidências, quando escalar |
| [`templates/`](templates/) | Relatório de incidente, passagem de turno |
| [`portfolio/`](portfolio/README.md) | **Laboratórios guiados** + como montar seu portfólio |
| [`exemplos/`](exemplos/) | Logs e IoCs **fictícios** para treino |

## ⚡ Fluxo "mais rápido que o atacante"
**1. Preservar** logs → **2. Conter** (com aprovação) → **3. Triar** → **4. Escalar** → **5. Relatar**

`Preservar-Logs.ps1` / `preservar_logs.sh` → `Isolar-Host.ps1` / `bloquear_ip.sh` → `IIS-Triagem.ps1` / `triagem_*` → [`templates/passagem-de-turno.md`](templates/passagem-de-turno.md) → [`templates/relatorio-incidente.md`](templates/relatorio-incidente.md)

## ✅ Status de testes
| Grupo | Situação |
|---|---|
| Bash e Python | Testados em Linux (ShellCheck + execução com dados fictícios) |
| PowerShell | **Escritos, mas ainda não validados em Windows.** Teste em VM antes e abra uma *issue* se algo falhar |
| CVEs | Confirme versões e patches no fabricante, NVD e CISA KEV |

## 🤝 Contribuindo
Veja [`CONTRIBUTING.md`](CONTRIBUTING.md). Testes dos `.ps1` em Windows são muito bem-vindos.

## 📄 Licença
[MIT](LICENSE) — uso livre, **sem garantia**. Lembre-se do [aviso de uso](AVISO.md).
