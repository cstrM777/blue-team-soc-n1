#!/usr/bin/env bash
# AVISO: uso ACADEMICO, em ambiente controlado (VM de laboratorio ou sistema autorizado por escrito). Veja AVISO.md na raiz.
# preservar_logs.sh — Copia logs importantes ANTES que o atacante apague. Gera hash de tudo.
# Uso: sudo ./preservar_logs.sh [pasta-destino]   (idealmente um disco/compartilhamento externo)
set -u
DEST="${1:-./logs_preservados_$(hostname)_$(date -u +%Y%m%dT%H%M%SZ)}"
mkdir -p "$DEST"

copiar() { [ -e "$1" ] && cp -a --parents "$1" "$DEST" 2>/dev/null && echo "ok   $1" || echo "falta $1"; }

for f in /var/log/auth.log /var/log/secure /var/log/syslog /var/log/messages /var/log/audit \
         /var/log/cron /var/log/apache2 /var/log/httpd /var/log/nginx /var/log/wtmp /var/log/btmp /var/log/lastlog \
         /etc/passwd /etc/group /etc/sudoers /etc/sudoers.d /etc/crontab /etc/cron.d /etc/ssh/sshd_config; do
  copiar "$f"
done

# Journal (se existir)
command -v journalctl >/dev/null && journalctl --no-pager --since "-7 days" > "$DEST/journal_7dias.txt" 2>&1
# Estado vivo
{ date -u; uname -a; w; last -n 100; ss -tulpn; ss -tnp; ps auxfww; } > "$DEST/estado_vivo.txt" 2>&1

( cd "$DEST" && find . -type f ! -name SHA256SUMS.txt -print0 | xargs -0 sha256sum > SHA256SUMS.txt )
echo
echo "Pronto: $DEST ($(du -sh "$DEST" | cut -f1)). Hashes em SHA256SUMS.txt."
echo "Próximo passo: copie para local externo e registre a cadeia de custódia."
