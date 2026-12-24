#!/usr/bin/env bash
# AVISO: uso ACADEMICO, em ambiente controlado (VM de laboratorio ou sistema autorizado por escrito). Veja AVISO.md na raiz.
# bloquear_ip.sh — Bloqueia (ou desbloqueia) um IP no firewall local. MODO TESTE por padrão.
# Uso:
#   sudo ./bloquear_ip.sh 203.0.113.50              # só MOSTRA o que faria
#   sudo ./bloquear_ip.sh 203.0.113.50 --executar   # aplica
#   sudo ./bloquear_ip.sh 203.0.113.50 --remover    # desfaz
# Antes: confirme que o IP não é seu, do gestor, de monitoramento ou de cliente. Registre quem aprovou.
set -eu
IP="${1:-}"; ACAO="${2:---teste}"
[[ "$IP" =~ ^([0-9]{1,3}\.){3}[0-9]{1,3}$ ]] || { echo "IP inválido (use IPv4 simples)."; exit 1; }
for o in ${IP//./ }; do [ "$o" -le 255 ] || { echo "IP inválido."; exit 1; }; done

if   command -v ufw       >/dev/null && ufw status 2>/dev/null | grep -q active; then FW=ufw
elif command -v nft       >/dev/null; then FW=nft
elif command -v iptables  >/dev/null; then FW=iptables
else echo "Nenhum firewall conhecido (ufw/nft/iptables)."; exit 1; fi

case "$FW:$ACAO" in
  ufw:--executar)      ufw insert 1 deny from "$IP" to any comment "SOC $(date -u +%F)";;
  ufw:--remover)       ufw delete deny from "$IP" to any;;
  iptables:--executar) iptables -I INPUT 1 -s "$IP" -j DROP; iptables -I OUTPUT 1 -d "$IP" -j DROP;;
  iptables:--remover)  iptables -D INPUT -s "$IP" -j DROP; iptables -D OUTPUT -d "$IP" -j DROP;;
  nft:--executar)      nft add table inet soc 2>/dev/null || true
                       nft add chain inet soc in  '{ type filter hook input priority -10; }' 2>/dev/null || true
                       nft add chain inet soc out '{ type filter hook output priority -10; }' 2>/dev/null || true
                       nft add rule inet soc in  ip saddr "$IP" drop
                       nft add rule inet soc out ip daddr "$IP" drop;;
  nft:--remover)       echo "Para remover no nft: 'nft -a list table inet soc' e 'nft delete rule inet soc <chain> handle <N>'";;
  *:--teste)           echo "[TESTE] Firewall detectado: $FW. Bloquearia entrada E saída do IP $IP. Rode com --executar.";;
  *) echo "Ação inválida"; exit 1;;
esac
[ "$ACAO" = "--teste" ] && exit 0
echo "Registro: $(date -u +%FT%TZ) | $FW | $ACAO | $IP | operador: ${SUDO_USER:-${USER:-desconhecido}}" | tee -a bloqueios_soc.log
echo "Obs.: regras podem se perder ao reiniciar (persista conforme a política da empresa)."
