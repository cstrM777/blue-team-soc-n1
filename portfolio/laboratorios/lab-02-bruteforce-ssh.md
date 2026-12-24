# Lab 02 — Brute force em SSH (do ponto de vista de quem defende)

**Objetivo:** reconhecer tentativas de senha em `auth.log`, ranquear IPs e planejar o bloqueio.  **Tempo:** 1 h  **Nível:** ⭐

## Preparação
- VM Linux com `openssh-server` rodando (Lab 00). A segunda VM (Windows ou Linux) faz o papel do "usuário errando a senha".

## Passo a passo
1. Da segunda VM, tente entrar **manualmente** com senha errada ~10 vezes: `ssh usuario@10.10.10.10`. Depois entre **uma vez com a senha certa**.
2. Na VM Linux, veja o log: `sudo grep -E "Failed|Accepted" /var/log/auth.log | tail -30` (em RHEL: `/var/log/secure`).
3. Rode: `./scripts/linux/top_ips_logs.sh auth /var/log/auth.log`
4. Rode: `sudo ./scripts/linux/bruteforce_ssh.sh`
5. Simule o bloqueio **em modo teste**: `sudo ./scripts/linux/bloquear_ip.sh 10.10.10.20` (sem `--executar`). Depois, se quiser, execute e remova com `--remover`.
6. Releia `playbooks/brute-force.md` e decida: é brute force ou usuário esquecido? Houve sucesso?

## Perguntas
1. Qual IP mais falhou e quantas vezes? 2. Houve login com sucesso do mesmo IP? 3. O que isso muda na severidade? 4. Três medidas de prevenção.

<details><summary>Gabarito</summary>

1. O IP da segunda VM, com ~10 falhas (`Failed password`).
2. Sim: uma linha `Accepted password` do mesmo IP → falhas seguidas de sucesso = tratar como possível comprometimento → **escalar para N2**, ver atividade pós-login.
3. Sobe de baixa/média para alta (sucesso após falhas).
4. Chaves SSH sem senha por senha (`PasswordAuthentication no`), `fail2ban`, restringir origem por firewall/VPN, MFA, desativar login de root.
</details>

## Entregável
Mini-relatório (10 linhas) com a linha do tempo, IPs, classificação (verdadeiro positivo?) e medidas recomendadas.
