#!/usr/bin/env bash
# AVISO: uso ACADEMICO, em ambiente controlado (VM de laboratorio ou sistema autorizado por escrito). Veja AVISO.md na raiz.
# cripto_arquivo.sh — Criptografa / descriptografa arquivos com AES-256 (OpenSSL).
# Uso defensivo: proteger evidências e relatórios antes de enviar ou guardar.
#   ./cripto_arquivo.sh cifrar    evidencia.zip          -> evidencia.zip.enc
#   ./cripto_arquivo.sh decifrar  evidencia.zip.enc      -> evidencia.zip
# A senha é pedida no terminal (não fica no histórico). GUARDE-A em um cofre — sem ela não há recuperação.
# Envie a senha por canal DIFERENTE do arquivo.
set -eu
PASS=()
[ -n "${SOC_SENHA:-}" ] && PASS=(-pass env:SOC_SENHA)
modo="${1:-}"; arq="${2:-}"
[ -z "$modo" ] || [ -z "$arq" ] && { echo "Uso: $0 cifrar|decifrar <arquivo>"; exit 1; }
[ -f "$arq" ] || { echo "Arquivo não existe: $arq"; exit 1; }
command -v openssl >/dev/null || { echo "openssl não instalado"; exit 1; }

case "$modo" in
  cifrar)
    saida="$arq.enc"
    [ -e "$saida" ] && { echo "Já existe $saida; mova ou apague."; exit 1; }
    openssl enc -aes-256-cbc -salt -pbkdf2 -iter 200000 "${PASS[@]}" -in "$arq" -out "$saida"
    echo "Criado: $saida"
    echo "SHA-256 do cifrado:"; sha256sum "$saida"
    ;;
  decifrar)
    saida="${arq%.enc}"
    [ "$saida" = "$arq" ] && saida="$arq.dec"
    [ -e "$saida" ] && { echo "Já existe $saida; mova ou apague."; exit 1; }
    openssl enc -d -aes-256-cbc -pbkdf2 -iter 200000 "${PASS[@]}" -in "$arq" -out "$saida"
    echo "Criado: $saida"
    ;;
  *) echo "Modo inválido"; exit 1 ;;
esac
# Para automação (menos seguro): defina SOC_SENHA no ambiente e o script não pergunta.
# Observação: este formato NÃO tem verificação de integridade embutida. Sempre confira o SHA-256 depois de transferir.
# Para algo mais robusto: gpg --symmetric --cipher-algo AES256 <arquivo>
