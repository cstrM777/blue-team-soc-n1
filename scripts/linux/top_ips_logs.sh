#!/usr/bin/env bash
# AVISO: uso ACADEMICO, em ambiente controlado (VM de laboratorio ou sistema autorizado por escrito). Veja AVISO.md na raiz.
# top_ips_logs.sh — Ranking de IPs nos logs (auth e web). Garimpo rápido para brute force/varredura.
# Uso: ./top_ips_logs.sh auth   /var/log/auth.log      # falhas de senha SSH por IP
#      ./top_ips_logs.sh web    /var/log/nginx/access.log   # IPs com mais erros 4xx/5xx
#      ./top_ips_logs.sh url    /var/log/nginx/access.log <IP>  # o que um IP pediu
set -u
modo="${1:-}"; arq="${2:-}"
[ -r "$arq" ] || { echo "Uso: $0 auth|web|url <log> [ip]"; exit 1; }
case "$modo" in
  auth)
    echo "== Tentativas de senha falhas por IP"
    grep -E "Failed password|Invalid user" "$arq" | grep -oE '([0-9]{1,3}\.){3}[0-9]{1,3}' | sort | uniq -c | sort -rn | head -20
    echo; echo "== Usuários mais tentados"
    grep -E "Failed password|Invalid user" "$arq" | sed -E 's/.*(invalid user|for) ([^ ]+) from.*/\2/I' | sort | uniq -c | sort -rn | head -10
    echo; echo "== SUCESSOS (confira se algum IP acima aparece aqui!)"
    grep "Accepted" "$arq" | awk '{for(i=1;i<=NF;i++) if($i=="from") print $(i-3), $(i-1)" -> "$(i+1)}' | sort | uniq -c | sort -rn | head -15
    ;;
  web)
    echo "== IPs com mais respostas 4xx/5xx (formato Apache/Nginx 'combined')"
    awk '$9 ~ /^[45]/ {print $1}' "$arq" | sort | uniq -c | sort -rn | head -20
    echo; echo "== Principais User-Agents suspeitos"
    grep -Ei 'sqlmap|nikto|nmap|masscan|python-requests|curl/|wget/|zgrab|gobuster|dirbuster' "$arq" | awk -F'"' '{print $6}' | sort | uniq -c | sort -rn | head
    ;;
  url)
    ip="${3:?informe o IP}"
    grep "^$ip " "$arq" | awk '{print $4, $6, $7, $9}' | head -100
    ;;
  *) echo "Modo inválido"; exit 1;;
esac
