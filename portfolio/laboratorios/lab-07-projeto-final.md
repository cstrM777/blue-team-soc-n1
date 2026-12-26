# Lab 07 — Projeto final: relatório de incidente publicável

**Objetivo:** unir tudo (logs, eventos, IoCs, linha do tempo, recomendações) num caso para o seu portfólio.  **Tempo:** 3–4 h  **Nível:** ⭐⭐⭐

> ⚠️ Somente dados **fictícios** ou de laboratório. Nada de empresa, faculdade ou terceiros. Veja [`AVISO.md`](../../AVISO.md).

## Cenário
Use o caso fictício do Lab 03 (`exemplos/iis_log_exemplo_FICTICIO.log`) **ou** monte o seu: no laboratório, simule um brute force SSH (Lab 02) seguido de criação de conta e tarefa (Lab 04) e colete as evidências.

## Passo a passo
1. **Preservar:** rode `preservar_logs.sh` / `Preservar-Logs.ps1` e gere hash de tudo (Lab 06).
2. **Triar:** `analisa_iis_logs.py`, `triagem_linux.sh` ou `Triagem-Windows.ps1`.
3. **Linha do tempo (UTC):** junte 1ª sondagem → sucesso → persistência → (exfiltração).
4. **IoCs:** IP, arquivo, hash, conta, tarefa. Teste com `buscar_ioc.sh`.
5. **Classificar:** severidade e justificativa (`boas-praticas/quando-escalar-n1-n2.md`).
6. **Relatar:** preencha `templates/relatorio-incidente.md` e a passagem de turno `templates/passagem-de-turno.md`.
7. **Detecção nova:** escreva (ou adapte de `deteccoes/sigma/`) **uma regra** que teria pego o ataque mais cedo.
8. **Mapear MITRE** (`ataque-vs-defesa/ataque-vs-defesa.md`).
9. Publique em `portfolio/casos/` do **seu** repositório, usando `casos/modelo/modelo-caso.md`.

## Critérios de avaliação (autoavaliação)
- [ ] Linha do tempo em UTC, sem buracos · [ ] Evidências com hash · [ ] IoCs listados · [ ] Severidade justificada
- [ ] Recomendações práticas (imediata/curto/longo prazo) · [ ] 1 regra de detecção · [ ] Sem dados sensíveis · [ ] Texto claro para um gestor

## Entregável
Pasta do caso com: relatório, CSV da linha do tempo, lista de IoCs, regra de detecção e prints.
