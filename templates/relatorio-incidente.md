# Relatório de Incidente — modelo

**ID:** INC-AAAA-NNN · **Severidade:** Crítica / Alta / Média / Baixa · **Status:** Aberto / Contido / Erradicado / Encerrado
**Analista:** ______ · **Data de abertura (UTC):** ______ · **Fuso das máquinas:** ______

## 1. Resumo executivo (3–5 linhas, sem jargão)
O que aconteceu, quando, o que foi afetado, qual o impacto e qual o estado atual.

## 2. Escopo
| Item | Detalhe |
|---|---|
| Sistemas afetados | |
| Contas afetadas | |
| Dados envolvidos (pessoais? financeiros?) | |
| Usuários/clientes impactados | |

## 3. Linha do tempo (UTC)
| Hora UTC | Fonte | Evento | Evidência (ID / arquivo / hash) |
|---|---|---|---|
| | IIS log | 1ª sondagem | |
| | IIS log | 1º HTTP 200 (provável RCE) | |
| | Security 4688 | Processo suspeito | |
| | Security 4720 | Conta criada | |
| | Tasks | Tarefa agendada | |
| | 4688/rede | Exfiltração | |

## 4. Como o atacante entrou (vetor) e vulnerabilidade
CVE / senha fraca / phishing / exposição. Referência: ______

## 5. O que o atacante fez
Persistência · escalonamento · movimento lateral · coleta · exfiltração · evasão.

## 6. Indicadores de Comprometimento (IoCs)
| Tipo | Valor | Contexto |
|---|---|---|
| IP | | origem do ataque |
| IP:porta | | destino da exfiltração |
| Arquivo | | nome / caminho / tamanho |
| SHA-256 | | |
| Conta | | |
| Tarefa/serviço | | |

## 7. Ações tomadas (com hora e responsável)
| Hora UTC | Ação | Quem |
|---|---|---|

## 8. Recomendações
**Imediatas:** · **Curto prazo (30 dias):** · **Longo prazo:**

## 9. Lições aprendidas
O que funcionou, o que faltou (logs desligados? sem patch? sem MFA?), que regra de detecção nova será criada.

## 10. Anexos
Evidências com hash e cadeia de custódia · prints · CSVs da linha do tempo.
