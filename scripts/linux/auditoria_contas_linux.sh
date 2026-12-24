#!/usr/bin/env bash
# AVISO: uso ACADEMICO, em ambiente controlado (VM de laboratorio ou sistema autorizado por escrito). Veja AVISO.md na raiz.
# Auditoria de contas e acessos (somente leitura).
echo "== Contas com UID 0 (deve ser só root)"
awk -F: '$3==0{print $1}' /etc/passwd

echo; echo "== Contas com shell de login"
grep -vE '(nologin|false)$' /etc/passwd | cut -d: -f1,3,6,7

echo; echo "== Contas sem senha"
awk -F: '($2==""){print $1}' /etc/shadow 2>/dev/null

echo; echo "== Membros de sudo/wheel/admin"
getent group sudo wheel admin 2>/dev/null

echo; echo "== Regras sudo com NOPASSWD"
grep -rE 'NOPASSWD' /etc/sudoers /etc/sudoers.d 2>/dev/null

echo; echo "== authorized_keys encontrados"
find /home /root -name authorized_keys -type f -exec ls -l {} \; -exec cat {} \; 2>/dev/null

echo; echo "== Configuração SSH relevante"
grep -iE '^(PermitRootLogin|PasswordAuthentication|PubkeyAuthentication|MaxAuthTries|AllowUsers|PermitEmptyPasswords)' /etc/ssh/sshd_config 2>/dev/null

echo; echo "== Contas criadas/alteradas recentemente (passwd/shadow)"
ls -l --time-style=long-iso /etc/passwd /etc/shadow /etc/group
