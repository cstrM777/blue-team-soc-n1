#!/usr/bin/env bash
# AVISO: uso ACADEMICO, em ambiente controlado (VM de laboratorio ou sistema autorizado por escrito). Veja AVISO.md na raiz.
# hash_arquivos.sh — Calcula SHA-256 de arquivos/pastas e compara com lista anterior (integridade).
# Uso:
#   ./hash_arquivos.sh gerar   <arquivo|pasta> saida.sha256     # cria a lista
#   ./hash_arquivos.sh conferir saida.sha256                    # verifica se algo mudou
#   ./hash_arquivos.sh um <arquivo>                             # hash de um arquivo + link para consultar no VirusTotal
set -u
modo="${1:-}"
case "$modo" in
  gerar)
    alvo="${2:?informe arquivo ou pasta}"; saida="${3:?informe arquivo de saída}"
    find "$alvo" -type f -print0 | sort -z | xargs -0 sha256sum > "$saida"
    echo "$(wc -l < "$saida") hashes gravados em $saida ($(date -u +%FT%TZ) UTC)"
    sha256sum "$saida"
    ;;
  conferir)
    lista="${2:?informe a lista .sha256}"
    if sha256sum -c --quiet "$lista"; then echo "OK: nada mudou."; else echo "ATENÇÃO: arquivos acima foram ALTERADOS ou REMOVIDOS."; exit 2; fi
    ;;
  um)
    arq="${2:?informe o arquivo}"
    h=$(sha256sum "$arq" | awk '{print $1}')
    echo "SHA-256: $h"
    echo "Consulte (sem enviar o arquivo): https://www.virustotal.com/gui/file/$h"
    ;;
  *) echo "Uso: $0 gerar <alvo> <saida> | conferir <lista> | um <arquivo>"; exit 1 ;;
esac
