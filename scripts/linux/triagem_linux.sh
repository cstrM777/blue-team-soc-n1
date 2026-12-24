#!/usr/bin/env bash
# AVISO: uso ACADEMICO, em ambiente controlado (VM de laboratorio ou sistema autorizado por escrito). Veja AVISO.md na raiz.
# Triagem rápida Linux (somente leitura). Gera pasta com evidências + hashes.
# Uso: sudo ./triagem_linux.sh
set -u
OUT="triagem_$(hostname)_$(date -u +%Y%m%dT%H%M%SZ)"
mkdir -p "$OUT"
run() { local n="$1"; shift; { echo "# $*"; "$@"; } > "$OUT/$n.txt" 2>&1; }

run 01_info        uname -a
run 02_uptime      uptime
run 03_usuarios_logados w
run 04_ultimos_logins last -n 50
run 05_logins_falhos  lastb -n 50
run 06_processos   ps auxfww
run 07_portas      ss -tulpn
run 08_conexoes    ss -tnp
run 09_cron_sistema bash -c 'ls -la /etc/cron* ; cat /etc/crontab'
run 10_cron_usuarios bash -c 'for u in $(cut -d: -f1 /etc/passwd); do echo "== $u"; crontab -l -u "$u" 2>/dev/null; done'
run 11_servicos    systemctl list-units --type=service --state=running
run 12_timers      systemctl list-timers --all
run 13_arquivos_recentes bash -c 'find /etc /tmp /var/tmp /home /root -xdev -type f -mtime -3 2>/dev/null | head -500'
run 14_suid        bash -c 'find / -xdev -perm -4000 -type f 2>/dev/null'
run 15_modulos     lsmod
run 16_hosts       cat /etc/hosts
run 17_dns         cat /etc/resolv.conf
run 18_env_ld      bash -c 'cat /etc/ld.so.preload 2>/dev/null; echo "(vazio = ok)"'

( cd "$OUT" && sha256sum *.txt > SHA256SUMS.txt )
tar -czf "$OUT.tar.gz" "$OUT"
sha256sum "$OUT.tar.gz"
echo "Concluído: $OUT.tar.gz"
