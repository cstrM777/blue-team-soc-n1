#!/usr/bin/env bash
# AVISO: uso ACADEMICO, em ambiente controlado (VM de laboratorio ou sistema autorizado por escrito). Veja AVISO.md na raiz.
# scan_portas.sh — Verifica portas TCP abertas de um host SEU (ou autorizado). Não precisa de nmap.
# Uso:   ./scan_portas.sh <ip|host> [portas]
#        ./scan_portas.sh 192.168.1.10                 # portas comuns
#        ./scan_portas.sh 192.168.1.10 20-1024         # faixa
#        ./scan_portas.sh 192.168.1.10 22,80,443,3389  # lista
# ATENÇÃO: só use em sistemas que você administra ou tem autorização por escrito.
set -u
ALVO="${1:-}"
[ -z "$ALVO" ] && { echo "Uso: $0 <ip|host> [portas]"; exit 1; }
PORTAS="${2:-21,22,23,25,53,80,110,135,139,143,389,443,445,636,993,1433,1521,3306,3389,5432,5900,5985,5986,8080,8443}"
TIMEOUT=1

expandir() {  # "20-25,80" -> 20 21 22 23 24 25 80
  local p
  IFS=',' read -ra itens <<< "$1"
  for p in "${itens[@]}"; do
    if [[ "$p" == *-* ]]; then seq "${p%-*}" "${p#*-}"; else echo "$p"; fi
  done
}

declare -A NOMES=([21]=FTP [22]=SSH [23]=TELNET [25]=SMTP [53]=DNS [80]=HTTP [110]=POP3 [135]=RPC [139]=NetBIOS \
 [143]=IMAP [389]=LDAP [443]=HTTPS [445]=SMB [636]=LDAPS [993]=IMAPS [1433]=MSSQL [1521]=Oracle [3306]=MySQL \
 [3389]=RDP [5432]=Postgres [5900]=VNC [5985]=WinRM [5986]=WinRM-S [8080]=HTTP-alt [8443]=HTTPS-alt)
RISCO=" 21 23 135 139 445 3389 5900 5985 "   # portas que merecem atenção extra se expostas

echo "Alvo: $ALVO | $(date -u +%FT%TZ) UTC"
abertas=0
for porta in $(expandir "$PORTAS"); do
  if timeout "$TIMEOUT" bash -c "exec 3<>/dev/tcp/$ALVO/$porta" 2>/dev/null; then
    nome="${NOMES[$porta]:-?}"
    marca=""
    [[ "$RISCO" == *" $porta "* ]] && marca="  <-- confira se precisa estar aberta"
    printf "ABERTA  %-6s %s%s\n" "$porta" "$nome" "$marca"
    abertas=$((abertas+1))
  fi
done
echo "Total abertas: $abertas"
echo "Dica: compare com a lista de serviços autorizados. Porta aberta sem dono conhecido = investigar."
