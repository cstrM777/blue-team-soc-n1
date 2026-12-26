# Relatório de Incidente — Servidor IIS (NemesIIS, caso de laboratório)

**ID:** INC-LAB-001 · **Severidade:** Alta (proposta) · **Status:** Aberto (escalado ao N2)
**Analista:** Marcelo Castro (N1) · **Data de abertura (UTC):** 2026-12-25 23:20 · **Fuso das máquinas:** UTC (logs do IIS)

> Caso de laboratório com log fictício (`exemplos/iis_log_exemplo_FICTICIO.log`). Nenhum dado real.

## 1. Resumo executivo
Em 11/12/2026, entre 11:24 e 11:28 UTC, o IP 192.168.45.132 fez uma sequência de requisições com padrão do ataque NemesIIS contra o servidor web. Após 12 tentativas recusadas (HTTP 400), uma teve sucesso às 11:25:53, o que indica provável execução remota de código. Depois disso, o arquivo `/shell.aspx` recebeu 3 requisições POST, sugerindo uso de um web shell. O impacto no servidor ainda não foi confirmado, porque só o log do IIS foi analisado. O caso foi escalado ao N2.

## 2. Escopo
| Item | Detalhe |
|---|---|
| Sistemas afetados | Servidor web IIS (nome: PENDENTE) |
| Contas afetadas | PENDENTE (conferir 4720/4732 e conta do pool no Security.evtx) |
| Dados envolvidos (pessoais? financeiros?) | Não identificado até agora (PENDENTE) |
| Usuários/clientes impactados | PENDENTE |

## 3. Linha do tempo (UTC)
| Hora UTC | Fonte | Evento | Evidência (ID / arquivo / hash) |
|---|---|---|---|
| 2026-12-11 11:24:50 | IIS log | 1ª requisição do IP 192.168.45.132 (GET /) | log do IIS |
| 2026-12-11 11:24:55 a 11:25:50 | IIS log | 1ª sondagem: 12 requisições HTTP 400 com padrão NemesIIS | log do IIS (`(S(`, `/.../`, `WinSxS`, `aspnet_webadmin`) |
| 2026-12-11 11:25:53 | IIS log | 1º HTTP 200 após os erros (provável RCE) | log do IIS |
| 2026-12-11 11:26 a 11:28 | IIS log | 3 requisições POST em `/shell.aspx` (HTTP 200) | log do IIS |
| PENDENTE | Security 4688 | Processos suspeitos (w3wp.exe criando vbc/csc/cmd) | Security.evtx |
| PENDENTE | Security 4720 | Conta criada | Security.evtx |
| PENDENTE | Tasks | Tarefa agendada | Windows\System32\Tasks |
| PENDENTE | 4688/rede | Exfiltração | Security.evtx / $MFT |

### Evidências (prints)

![Saída do script analisa_iis_logs.py: 12 erros HTTP 400 do IP 192.168.45.132 e 1º HTTP 200 às 11:25:53 (provável RCE)](prints/01-saida-script-erros-400.png)

*Figura 1 — Saída do `analisa_iis_logs.py` sobre o log do IIS. Mostra o IP com mais erros, a contagem de HTTP 400 e o 1º HTTP 200 após os erros.*

## 4. Como o atacante entrou (vetor) e vulnerabilidade
Exploração de aplicação web pública. Padrão compatível com a vulnerabilidade **CVE-2026-142748 (NemesIIS)**, RCE sem autenticação no ASP.NET clássico sob IIS. Confirmar a versão do .NET Framework e o patch no servidor. Referência: avisos da Microsoft, Huntress e Picus.

## 5. O que o atacante fez
- **Execução:** provável RCE às 11:25:53 (a confirmar no 4688).
- **Persistência:** web shell provável em `/shell.aspx`. Conta e tarefa agendada: PENDENTE (sem evidência nos logs analisados).
- **Escalonamento / movimento lateral / coleta / exfiltração / evasão:** PENDENTE (não observável só pelo log do IIS).

## 6. Indicadores de Comprometimento (IoCs)
| Tipo | Valor | Contexto |
|---|---|---|
| IP | 192.168.45.132 | origem do ataque |
| IP:porta | PENDENTE | destino da exfiltração (nenhuma evidência até agora) |
| Arquivo | /shell.aspx (tamanho: PENDENTE) | provável web shell |
| SHA-256 | PENDENTE | calcular no servidor |
| Conta | PENDENTE | |
| Tarefa/serviço | PENDENTE | |
| Padrão de URL | /(S(...))/.../Windows/WinSxS/.../aspnet_webadmin/default.aspx | assinatura NemesIIS |

## 7. Ações tomadas (com hora e responsável)
| Hora UTC | Ação | Quem |
|---|---|---|
| 2026-12-25 23:20 | Análise do log com `analisa_iis_logs.py`; nada foi alterado no servidor | Marcelo (N1) |
| PENDENTE | Escalonamento ao N2 com resumo, CSV da linha do tempo e IoCs | Marcelo (N1) |

## 8. Recomendações
**Imediatas:** preservar logs (evtx e IIS), calcular hash do `shell.aspx` sem apagá-lo, bloquear o IP com aprovação, avaliar isolamento do servidor.
**Curto prazo (30 dias):** aplicar a atualização do .NET Framework e reiniciar o servidor, trocar as machineKeys do ASP.NET e credenciais, procurar contas, tarefas e serviços criados, ligar auditoria de processos com linha de comando.
**Longo prazo:** WAF na frente do IIS, enviar logs para um SIEM, alerta para `w3wp.exe` iniciando shell e para arquivos `.aspx` novos em `wwwroot`.

## 9. Lições aprendidas
- **Funcionou:** o log do IIS bastou para montar a história inicial do ataque.
- **Faltou:** evidências do servidor (4688, 4720, 4698, `$MFT`), hash do web shell e confirmação do patch.
- **Detecção nova:** alerta para rajada de HTTP 400 seguida de HTTP 200 do mesmo IP, e para URLs com `(S(` e `/.../`.
- O status HTTP não prova sucesso ou falha da exploração. 404 e 500 também podem ser exploração.

## 10. Anexos
`linha_do_tempo_iis.csv` (gerado pelo script) · saída do `analisa_iis_logs.py` · hashes: PENDENTE (cadeia de custódia ainda não iniciada).