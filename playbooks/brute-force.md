# Playbook – Brute Force / Password Spraying

**Gatilho:** muitos logons falhos (Win 4625 / auth.log "Failed password") de uma origem ou contra muitas contas.

## Triagem
1. Origem: IP interno ou externo? Reputação (AbuseIPDB, VirusTotal, GreyNoise).
2. Alvo: uma conta (brute force) ou muitas contas com poucas tentativas (spraying)?
3. **Houve sucesso depois das falhas?** (Win 4624 / "Accepted password") → tratar como possível comprometimento.
4. Serviço: RDP, SSH, VPN, portal web, O365?

## Ações
- Sem sucesso: bloquear IP no firewall/WAF, registrar e monitorar.
- Com sucesso: **escalar para N2**, desabilitar conta, encerrar sessões, forçar redefinição + MFA, procurar atividade pós-logon (novos processos, contas, tarefas).
- Spraying: verificar todas as contas visadas, não só a que logou.

## Prevenção a recomendar
Bloqueio de conta/rate limit, MFA, restrição de origem, fail2ban, desativar RDP exposto.
