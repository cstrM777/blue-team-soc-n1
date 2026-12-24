# Lab 05 — Rede: portas abertas e conexões

**Objetivo:** descobrir que portas a sua VM expõe, qual processo é o dono e identificar uma conexão "suspeita" criada por você.  **Tempo:** 1 h  **Nível:** ⭐⭐

> ⚠️ Escaneie **somente** as VMs do seu laboratório (rede host-only). Veja [`AVISO.md`](../../AVISO.md).

## Preparação
- Duas VMs na mesma rede interna (Lab 00): **Alvo** (Linux ou Windows) e **Analista**.
- No Alvo, suba um serviço de teste: Linux `python3 -m http.server 8080` · Windows `python -m http.server 8080` (ou ative RDP/SSH de lab).

## Passo a passo
1. **No Alvo**, veja o que escuta: Linux `sudo ss -tulpn` · Windows `.\scripts\windows\Conexoes-Ativas.ps1`.
2. **Do Analista**, escaneie o Alvo: Linux `./scripts/linux/scan_portas.sh <IP-do-alvo>` · Windows `.\scripts\windows\Scan-Portas.ps1 -Alvo <IP-do-alvo>`.
3. Compare as duas listas: toda porta aberta tem um processo e um motivo conhecidos?
4. **Crie uma "conexão suspeita" de lab:** no Alvo, `nc`/`curl`/`Test-NetConnection` para uma porta alta (ex.: `4444`) da VM Analista (onde você abriu `nc -l 4444`).
5. No Alvo rode `./scripts/linux/conexoes_ativas.sh` ou `Conexoes-Ativas.ps1` e ache a conexão (seção de portas incomuns / `PORTA-C2?`).
6. Consulte `playbooks/por-porta-tcp.md` para as portas encontradas.
7. Feche o que não deveria estar aberto (pare o serviço de teste) e rode o scan de novo.

## Perguntas
1. Quais portas estavam abertas? 2. Qual processo e qual caminho está na 8080? 3. Que informação da conexão para a 4444 chamou atenção? 4. Qual a ação do N1 se isso fosse real?

<details><summary>Gabarito</summary>

1. As do seu serviço de teste (8080) e as do sistema (ex.: 22 ou 3389/445, conforme o SO).
2. `python`/`python3`, caminho do interpretador, usuário que iniciou.
3. Porta de destino típica de shell reverso/C2 e processo incomum fazendo conexão de saída.
4. Coletar (`Preservar-Logs`/`triagem`), anotar IP:porta e processo, consultar reputação, **escalar ao N2** com a evidência e só isolar com aprovação.
</details>

## Entregável
Tabela: porta · serviço · processo/caminho · necessário? (sim/não) · ação.
