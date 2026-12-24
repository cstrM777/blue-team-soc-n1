# Boas práticas — o que o N1 faz, o que é do N2, e quando escalar

| N1 (você) | N2 / Resposta a incidentes |
|---|---|
| Recebe e classifica o alerta | Investigação profunda, forense |
| Confirma se é falso positivo | Decide contenção em produção |
| Coleta o básico (scripts de triagem) | Análise de malware, memória |
| Enriquece (IP, hash, domínio) | Erradica e recupera |
| Documenta e escala com contexto | Define lições e novas regras |

## Escale **imediatamente** se
- Houve **sucesso** depois de várias falhas (brute force deu certo).
- Servidor exposto com processo filho suspeito (`w3wp` → `cmd`).
- Conta privilegiada nova ou grupo privilegiado alterado.
- Log apagado, antivírus/EDR desligado.
- Sinais de exfiltração ou criptografia de arquivos.
- Dado pessoal ou financeiro possivelmente envolvido.
- Você **não tem certeza** e a máquina é crítica.

## Um bom escalonamento tem
1. **O quê** (1 linha) · 2. **Onde** (host, IP) · 3. **Quando** (UTC) · 4. **Evidência** (IDs, prints, hashes) · 5. **O que já foi feito** · 6. **O que você sugere**.

Exemplo:
> `SRV-WEB01`, 11:25Z: `w3wp.exe` criou `vbc.exe` x8 e conta `svcbackup` às 11:29Z (4720). IP origem 192.168.45.132. Coletei logs e triagem (SHA-256 em anexo). Sugiro isolar. Aguardo decisão.

## Severidade (sugestão)
| Nível | Exemplo | Tempo de resposta |
|---|---|---|
| Crítico | Ransomware, exfiltração confirmada, DC comprometido | Imediato |
| Alto | Web shell, conta privilegiada indevida | < 30 min |
| Médio | Brute force sem sucesso persistente, malware bloqueado | < 4 h |
| Baixo | Varredura externa genérica | Dia útil |

## Hábitos que fazem diferença
- Anote **enquanto investiga**, não depois.
- Um alerta fechado sem nota = trabalho perdido.
- Dúvida? Pergunte. Errar por silêncio custa mais.
- Passe turno com `templates/passagem-de-turno.md`.
