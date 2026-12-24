#!/usr/bin/env bash
# AVISO: uso ACADEMICO, em ambiente controlado (VM de laboratorio ou sistema autorizado por escrito). Veja AVISO.md na raiz.
# permissoes_perigosas.sh — Procura permissões e configurações que facilitam escalonamento (somente leitura).
# Uso: sudo ./permissoes_perigosas.sh [diretório-raiz]   (padrão: /)
set -u
RAIZ="${1:-/}"
t() { echo; echo "=== $* ==="; }

t "1) Usuários com UID 0 (só 'root' deveria aparecer)"
awk -F: '$3==0 {print $1}' /etc/passwd

t "2) Contas sem senha (campo vazio no shadow)"
awk -F: '($2=="") {print $1}' /etc/shadow 2>/dev/null || echo "(precisa de root)"

t "3) Arquivos SUID/SGID (conferir se são conhecidos)"
find "$RAIZ" -xdev \( -perm -4000 -o -perm -2000 \) -type f 2>/dev/null | head -80

t "4) Arquivos graváveis por qualquer usuário (fora de /tmp e /proc)"
find "$RAIZ" -xdev -type f -perm -0002 -not -path '/proc/*' -not -path '/tmp/*' -not -path '/var/tmp/*' 2>/dev/null | head -50

t "5) Diretórios graváveis por todos SEM sticky bit"
find "$RAIZ" -xdev -type d -perm -0002 ! -perm -1000 -not -path '/proc/*' 2>/dev/null | head -30

t "6) Arquivos sem dono ou sem grupo (podem ser restos de usuário apagado)"
find "$RAIZ" -xdev \( -nouser -o -nogroup \) 2>/dev/null | head -30

t "7) Permissões de arquivos sensíveis"
ls -l /etc/passwd /etc/shadow /etc/sudoers /etc/ssh/sshd_config 2>/dev/null
echo "(esperado: shadow 640 ou 600; sudoers 440; passwd 644)"

t "8) sudo sem senha (NOPASSWD)"
grep -rE 'NOPASSWD' /etc/sudoers /etc/sudoers.d/ 2>/dev/null || echo "nenhum"

t "9) Chaves SSH autorizadas (confira cada uma)"
for f in /root/.ssh/authorized_keys /home/*/.ssh/authorized_keys; do
  [ -f "$f" ] && { echo "-- $f ($(stat -c '%y' "$f" | cut -d. -f1))"; awk '{print "   " $1, substr($2,1,20) "...", $NF}' "$f"; }
done

t "10) SSH: login de root e senha permitidos?"
grep -Ei '^(PermitRootLogin|PasswordAuthentication|PubkeyAuthentication)' /etc/ssh/sshd_config 2>/dev/null

t "11) Home de usuários legíveis por todos"
find /home -maxdepth 1 -mindepth 1 -type d -perm -o+r 2>/dev/null

echo
echo "Interpretação: qualquer item inesperado → anote caminho, dono e data (stat) e escale. Não altere antes de documentar."
