#!/usr/bin/env python3
# AVISO: uso ACADEMICO, em ambiente controlado (VM de laboratorio ou sistema autorizado por escrito). Veja AVISO.md na raiz.
"""
hashes_pasta.py — Calcula SHA-256 de todos os arquivos de uma pasta e (opcional) compara com uma
lista anterior (baseline). Serve para: registrar evidências e achar arquivos novos/alterados.

Uso:
  python3 hashes_pasta.py <pasta> --coletor "Seu Nome" --saida hashes.csv
  python3 hashes_pasta.py <pasta> --comparar baseline.csv     # mostra NOVOS / ALTERADOS / REMOVIDOS

Somente leitura. Sem dependências.
"""
import argparse
import csv
import hashlib
import socket
import sys
from datetime import datetime, timezone
from pathlib import Path


def sha256(caminho: Path) -> str:
    h = hashlib.sha256()
    with caminho.open("rb") as f:
        for bloco in iter(lambda: f.read(1024 * 1024), b""):
            h.update(bloco)
    return h.hexdigest()


def varrer(pasta: Path):
    for p in sorted(pasta.rglob("*")):
        if p.is_file() and not p.is_symlink():
            try:
                yield p, sha256(p), p.stat().st_size
            except (PermissionError, OSError) as e:
                print(f"[aviso] não consegui ler {p}: {e}", file=sys.stderr)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("pasta")
    ap.add_argument("--saida", default="hashes.csv")
    ap.add_argument("--coletor", default="")
    ap.add_argument("--comparar", help="CSV anterior gerado por este script")
    a = ap.parse_args()

    pasta = Path(a.pasta).resolve()
    if not pasta.is_dir():
        sys.exit("Pasta inválida.")
    agora = datetime.now(timezone.utc).strftime("%Y-%m-%d %H:%M:%SZ")
    host = socket.gethostname()

    atual = {}
    with open(a.saida, "w", newline="", encoding="utf-8") as f:
        w = csv.writer(f)
        w.writerow(["hora_utc", "coletor", "host", "caminho", "sha256", "tamanho"])
        for p, h, tam in varrer(pasta):
            rel = str(p.relative_to(pasta))
            atual[rel] = h
            w.writerow([agora, a.coletor, host, str(p), h, tam])
    print(f"{len(atual)} arquivos → {a.saida}")

    if a.comparar:
        antigo = {}
        with open(a.comparar, newline="", encoding="utf-8") as f:
            for lin in csv.DictReader(f):
                try:
                    rel = str(Path(lin["caminho"]).resolve().relative_to(pasta))
                except ValueError:
                    rel = lin["caminho"]
                antigo[rel] = lin["sha256"]
        novos = sorted(set(atual) - set(antigo))
        removidos = sorted(set(antigo) - set(atual))
        alterados = sorted(k for k in atual if k in antigo and atual[k] != antigo[k])
        for titulo, lst in (("NOVOS", novos), ("ALTERADOS", alterados), ("REMOVIDOS", removidos)):
            print(f"\n== {titulo} ({len(lst)})")
            for x in lst[:200]:
                print("  ", x)


if __name__ == "__main__":
    main()
