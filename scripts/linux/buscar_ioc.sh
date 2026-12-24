#!/usr/bin/env bash
# AVISO: uso ACADEMICO, em ambiente controlado (VM de laboratorio ou sistema autorizado por escrito). Veja AVISO.md na raiz.
# buscar_ioc.sh — Procura IOCs (IPs, domínios, hashes, nomes de arquivo) numa pasta de logs/coleta.
# Uso: ./buscar_ioc.sh iocs.txt <pasta>
#   iocs.txt = um indicador por linha (linhas com # são ignoradas). Exemplo em exemplos/iocs_exemplo.txt
set -u
LISTA="${1:-}"; PASTA="${2:-}"
[ -r "$LISTA" ] && [ -d "$PASTA" ] || { echo "Uso: $0 iocs.txt <pasta>"; exit 1; }
grep -vE '^\s*(#|$)' "$LISTA" | while read -r ioc; do
  n=$(grep -rIlF -- "$ioc" "$PASTA" 2>/dev/null | wc -l)
  if [ "$n" -gt 0 ]; then
    echo "ACHOU  '$ioc' em $n arquivo(s):"
    grep -rIlF -- "$ioc" "$PASTA" 2>/dev/null | head -5 | sed 's/^/        /'
  else
    echo "nada   '$ioc'"
  fi
done
echo
echo "Hash de arquivo (SHA-256) só será encontrado se estiver em texto (ex.: relatório do EDR). Para achar o ARQUIVO pelo hash, use hash_arquivos.sh/hashes_pasta.py e compare."
