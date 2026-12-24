#!/usr/bin/env bash
# AVISO: uso ACADEMICO, em ambiente controlado (VM de laboratorio ou sistema autorizado por escrito). Veja AVISO.md na raiz.
# conexoes_ativas.sh — Mostra quem está conectado ao servidor e o que está escutando (somente leitura).
# Uso: sudo ./conexoes_ativas.sh
set -u
command -v ss >/dev/null || { echo "Precisa do comando 'ss' (pacote iproute2)."; exit 1; }

echo "=== 1) Portas ESCUTANDO (serviços) ==="
ss -tulpnH 2>/dev/null | awk '{printf "%-6s %-28s %s\n",$1,$5,$7}'

echo
echo "=== 2) IPs remotos com conexões ESTABELECIDAS (quantidade por IP) ==="
ss -tnH state established 2>/dev/null | awk '{ip=$4; sub(/:[0-9]+$/,"",ip); print ip}' \
  | sort | uniq -c | sort -rn | head -20

echo
echo "=== 3) Conexões ESTABELECIDAS com processo (remoto -> processo) ==="
ss -tnpH state established 2>/dev/null | awk '{print $4" <- "$3" | "$5" | "$6}' | head -40 | sed 's/users://'

echo
echo "=== 4) Conexões de SAÍDA para portas incomuns (não 22/53/80/123/443) ==="
ss -tnpH state established 2>/dev/null | awk '{
   rp=$4; sub(/.*:/,"",rp);
   if (rp !~ /^(22|53|80|123|443)$/) print $3" -> "$4" | "$5
 }' | head -30 | sed 's/users://'

echo
echo "=== 5) Processos rodando de /tmp, /dev/shm ou apagados (suspeito) ==="
achou=0
for e in /proc/[0-9]*/exe; do
  alvo=$(readlink "$e" 2>/dev/null) || continue
  case "$alvo" in /tmp/*|/dev/shm/*|*"(deleted)") echo "PID ${e#/proc/}: $alvo"; achou=1;; esac
done
[ "$achou" -eq 0 ] && echo "nenhum"

echo
echo "=== 6) Quem está logado agora ==="
w
echo
echo "Dica: IP remoto estranho → pesquise no AbuseIPDB/VirusTotal. Processo desconhecido → hash e caminho (ls -l /proc/<PID>/exe)."
