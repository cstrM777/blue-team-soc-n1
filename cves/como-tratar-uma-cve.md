# Como tratar uma CVE (passo a passo para N1)

**CVE** = número público de uma vulnerabilidade (ex.: `CVE-2021-44228`). Sua missão: responder 5 perguntas.

## As 5 perguntas
1. **Estou exposto?** Tenho o produto/versão afetada? (inventário, `Get-HotFix`, `dpkg -l`, `rpm -qa`)
2. **Está exposto à internet?** (varredura externa autorizada, firewall, Shodan do seu IP)
3. **Está sendo explorado?** Procure no [CISA KEV](https://www.cisa.gov/known-exploited-vulnerabilities-catalog) e no aviso do fabricante. Se sim → **prioridade máxima**.
4. **Já fui atacado?** Procure as assinaturas nos logs (cada CVE tem sinais próprios).
5. **Como corrijo?** Patch → se não der, mitigação (WAF, desativar recurso, restringir acesso) → se não der, isolar.

## Onde consultar (gratuito)
| Fonte | Para quê |
|---|---|
| NVD (nvd.nist.gov) | Descrição, CVSS, versões afetadas |
| CISA KEV | "Está sendo explorada?" |
| Aviso do fabricante (Microsoft MSRC, Red Hat, Ubuntu USN) | Patch e KB oficiais |
| EPSS (first.org/epss) | Probabilidade de exploração |
| Blog de IR (Huntress, DFIR Report, Datadog, Picus) | Como o ataque aparece nos logs |

## Prioridade (regra simples)
| Situação | Prazo |
|---|---|
| Explorada ativamente (KEV) + exposta à internet | **Horas** |
| Explorada + interna | 1–3 dias |
| CVSS ≥ 9 sem exploração conhecida, exposta | 1 semana |
| Demais | Ciclo normal de patch |

## Depois de aplicar o patch
- Confirme a versão (não confie só no "instalado com sucesso").
- Reinicie se o fabricante pedir.
- **Patch não remove invasor que já entrou.** Se estava exposto e vulnerável: procure web shell, contas, tarefas e troque credenciais/chaves.

Use `modelo-ficha-cve.md` para registrar cada análise.
