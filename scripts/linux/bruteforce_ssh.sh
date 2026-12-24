#!/usr/bin/env bash
# AVISO: uso ACADEMICO, em ambiente controlado (VM de laboratorio ou sistema autorizado por escrito). Veja AVISO.md na raiz.
# Resume tentativas SSH falhas por IP e usuário, e verifica sucessos dos mesmos IPs.
# Uso: ./bruteforce_ssh.sh [/var/log/auth.log]   (RHEL: /var/log/secure)
LOG="${1:-/var/log/auth.log}"
[ -r "$LOG" ] || { echo "Sem acesso a $LOG"; exit 1; }

echo "== Top 15 IPs com falhas"
grep -E "Failed password|Invalid user" "$LOG" | grep -oE '([0-9]{1,3}\.){3}[0-9]{1,3}' | sort | uniq -c | sort -rn | head -15

echo; echo "== Top 15 usuários alvo"
grep -E "Failed password" "$LOG" | sed -E 's/.*Failed password for (invalid user )?([^ ]+) from.*/\2/' | sort | uniq -c | sort -rn | head -15

echo; echo "== IPs com falhas E com login aceito (ATENÇÃO)"
FALHAS=$(grep -E "Failed password" "$LOG" | grep -oE '([0-9]{1,3}\.){3}[0-9]{1,3}' | sort -u)
for ip in $FALHAS; do
  grep -E "Accepted (password|publickey)" "$LOG" | grep -q "$ip" && echo "$ip"
done
