# Lab 03 — Logs do IIS: reconstrua um ataque (caso fictício)

**Objetivo:** achar a 1ª sondagem, o 1º RCE e o web shell a partir de um log.  **Tempo:** 1–2 h  **Nível:** ⭐⭐
**Material:** [`exemplos/iis_log_exemplo_FICTICIO.log`](../../exemplos/iis_log_exemplo_FICTICIO.log) (dados 100% fictícios).

## Passo a passo
1. **Primeiro faça à mão**: abra o log no Bloco de notas/VS Code. Os horários são UTC.
   - Procure o IP que mais aparece com erros 400.
2. Depois rode o script: `python3 scripts/python/analisa_iis_logs.py exemplos --saida minha_saida` (Windows: `py scripts\python\analisa_iis_logs.py exemplos --saida minha_saida`).
3. Abra `minha_saida/linha_do_tempo_iis.csv` no Excel.
4. Leia `playbooks/iis-webshell-rce.md` e liste o que você precisaria ver no `Security.evtx` (que **não** temos neste lab).

## Perguntas
1. IP do atacante e hora da 1ª requisição? 2. Quantos HTTP 400? 3. Hora do 1º HTTP 200 depois dos erros? 4. Que arquivo é o web shell e com que método é usado? 5. Que assinaturas aparecem nas URLs? 6. Por que 404/500 não provam que o ataque falhou?

<details><summary>Gabarito</summary>

1. `192.168.45.132`, às `11:24:50` (UTC).
2. `12`.
3. `11:25:53`.
4. `/shell.aspx`, via `POST` (parâmetro `c=` na query; ex.: `whoami`, `net user`).
5. `(S(` (sessão cookieless), `/.../`, `%E2%80%9C` (aspas curvas), `WinSxS`/`aspnet_webadmin`.
6. A exploração pode executar o código mesmo quando a resposta HTTP é de erro; confirme sempre nos eventos de processo (4688).
</details>

## Desafio extra
Escreva uma regra Sigma ou uma linha de `grep` que detecte as assinaturas acima em qualquer log de acesso.

## Entregável
Linha do tempo (tabela) + IoCs (IP, arquivo, parâmetro) + 3 recomendações. Use `templates/relatorio-incidente.md`.
