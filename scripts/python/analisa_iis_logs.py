#!/usr/bin/env python3
# AVISO: uso ACADEMICO, em ambiente controlado (VM de laboratorio ou sistema autorizado por escrito). Veja AVISO.md na raiz.
"""
analisa_iis_logs.py — Triagem rápida de logs do IIS (W3C) para SOC N1.

O que faz (somente leitura):
  1. Lê todos os *.log da pasta (ou um arquivo), respeitando a linha "#Fields:".
  2. Mostra os IPs mais "barulhentos" (muitos erros 4xx/5xx).
  3. Para o IP suspeito (automático ou --ip): 1ª requisição, qtde de HTTP 400,
     1º HTTP 200 depois da sondagem (provável 1º RCE), URLs mais acessadas.
  4. Procura assinaturas de ataque conhecidas (NemesIIS, traversal, web shell, etc.).
  5. Gera CSV de linha do tempo (UTC) para abrir no Excel / Timeline Explorer.

Uso:
  python3 analisa_iis_logs.py <pasta_ou_arquivo> [--ip 1.2.3.4] [--saida pasta]

Sem dependências externas (só Python 3.8+). Funciona no Windows e no Linux.
Horário dos logs do IIS = UTC (padrão).
"""
import argparse
import csv
import re
import sys
from collections import Counter, defaultdict
from pathlib import Path

ASSINATURAS = {
    "NemesIIS: sessão cookieless no caminho": re.compile(r"/\((?:S|X)\(", re.I),
    "NemesIIS: segmento '/.../'": re.compile(r"/\.\.\./"),
    "NemesIIS: aspas curvas / separador unicode": re.compile(r"%E2%80%(?:9C|9D|A8)|[\u201c\u201d\u2028]", re.I),
    "NemesIIS: WinSxS / aspnet_webadmin": re.compile(r"winsxs|aspnet_webadmin", re.I),
    "Path traversal (../ ou ..%2f)": re.compile(r"\.\./|\.\.\\|\.\.%2f|%2e%2e", re.I),
    "Web shell: .aspx suspeito em pasta de apoio": re.compile(r"/(?:aspnet_client|App_Start|Config|system_web)/[^/]+\.(?:aspx|ashx|asmx)", re.I),
    "Web shell: nome _vti_xxxxxx.aspx": re.compile(r"/_vti_[0-9a-f]{6}\.aspx", re.I),
    "Parâmetro de comando (cmd=, exec=, c=)": re.compile(r"(?:^|&)(?:cmd|exec|command|c)=", re.I),
    "Log4Shell / Shellshock": re.compile(r"\$\{jndi:|\(\)\s*\{", re.I),
    "SQL injection (union select / ' or 1=1)": re.compile(r"union(?:%20|\+|\s)+select|'(?:%20|\+|\s)*or(?:%20|\+|\s)*1=1", re.I),
}


def ler_logs(caminho: Path):
    arquivos = [caminho] if caminho.is_file() else sorted(caminho.rglob("*.log"))
    if not arquivos:
        sys.exit(f"Nenhum .log encontrado em {caminho}")
    for arq in arquivos:
        campos = []
        with arq.open("r", encoding="utf-8", errors="replace") as f:
            for linha in f:
                linha = linha.rstrip("\n")
                if linha.startswith("#Fields:"):
                    campos = linha[len("#Fields:"):].split()
                    continue
                if not linha or linha.startswith("#") or not campos:
                    continue
                partes = linha.split(" ")
                if len(partes) != len(campos):
                    continue
                reg = dict(zip(campos, partes))
                reg["_arquivo"] = arq.name
                reg["_ts"] = f"{reg.get('date', '')} {reg.get('time', '')}"
                yield reg


def get(reg, *nomes, padrao="-"):
    for n in nomes:
        if n in reg:
            return reg[n]
    return padrao


def main():
    ap = argparse.ArgumentParser(description="Triagem de logs IIS (W3C)")
    ap.add_argument("caminho", help="Pasta com logs (W3SVC1) ou arquivo .log")
    ap.add_argument("--ip", help="IP do atacante (se omitido, usa o IP com mais erros 4xx/5xx)")
    ap.add_argument("--saida", default=".", help="Pasta para gravar o CSV (padrão: atual)")
    args = ap.parse_args()

    regs = sorted(ler_logs(Path(args.caminho)), key=lambda r: r["_ts"])
    if not regs:
        sys.exit("Não consegui ler registros. O log tem a linha '#Fields:'?")

    print(f"\n=== {len(regs)} requisições lidas | {regs[0]['_ts']} → {regs[-1]['_ts']} (UTC) ===")

    # --- IPs barulhentos
    erros = Counter()
    total = Counter()
    for r in regs:
        ip = get(r, "c-ip")
        total[ip] += 1
        if get(r, "sc-status").startswith(("4", "5")):
            erros[ip] += 1
    print("\n[1] IPs com mais erros 4xx/5xx (candidatos a atacante)")
    print(f"{'IP':<18}{'erros':>8}{'total':>8}")
    for ip, n in erros.most_common(8):
        print(f"{ip:<18}{n:>8}{total[ip]:>8}")

    alvo = args.ip or (erros.most_common(1)[0][0] if erros else None)
    if not alvo:
        sys.exit("Sem erros para escolher um IP; use --ip.")
    meus = [r for r in regs if get(r, "c-ip") == alvo]
    print(f"\n[2] IP analisado: {alvo}  ({len(meus)} requisições)")
    print(f"    1ª requisição : {meus[0]['_ts']}  {get(meus[0], 'cs-method')} {get(meus[0], 'cs-uri-stem')}")
    print(f"    Última        : {meus[-1]['_ts']}")
    n400 = sum(1 for r in meus if get(r, "sc-status") == "400")
    print(f"    HTTP 400      : {n400}")
    st = Counter(get(r, "sc-status") for r in meus)
    print("    Status        : " + ", ".join(f"{k}={v}" for k, v in sorted(st.items())))

    # 1º 200 DEPOIS do primeiro erro (um "GET /" normal logo no início não conta como RCE)
    idx_erro = next((i for i, r in enumerate(meus) if get(r, "sc-status").startswith(("4", "5"))), None)
    primeiro_200 = None
    if idx_erro is not None:
        primeiro_200 = next((r for r in meus[idx_erro:] if get(r, "sc-status") == "200"), None)
    if primeiro_200:
        print(f"    1º HTTP 200 após os erros: {primeiro_200['_ts']}  {get(primeiro_200, 'cs-method')} "
              f"{get(primeiro_200, 'cs-uri-stem')}  ← provável 1º RCE (confirme no 4688 do Security.evtx)")
    else:
        print("    1º HTTP 200 após os erros: não encontrado (lembre: 404/500 também podem ser exploração)")

    print("\n[3] URLs mais acessadas por esse IP")
    for uri, n in Counter(get(r, "cs-uri-stem") for r in meus).most_common(8):
        print(f"    {n:>5}  {uri}")

    # --- assinaturas (em TODOS os IPs, não só o alvo)
    print("\n[4] Assinaturas de ataque encontradas (todos os IPs)")
    achados = defaultdict(list)
    for r in regs:
        texto = get(r, "cs-uri-stem") + "?" + get(r, "cs-uri-query", padrao="")
        for nome, rx in ASSINATURAS.items():
            if rx.search(texto):
                achados[nome].append(r)
    if not achados:
        print("    nenhuma")
    for nome, lst in achados.items():
        ips = Counter(get(x, "c-ip") for x in lst)
        print(f"    - {nome}: {len(lst)} ocorrências | 1ª em {lst[0]['_ts']} | IPs: {dict(ips.most_common(3))}")

    # --- novos .aspx com POST + 200 (candidatos a web shell)
    print("\n[5] Candidatos a web shell (POST/GET em .aspx/.ashx com HTTP 200, vindos do IP analisado)")
    cand = Counter()
    for r in meus:
        u = get(r, "cs-uri-stem").lower()
        if u.endswith((".aspx", ".ashx", ".asmx")) and get(r, "sc-status") == "200":
            cand[(get(r, "cs-uri-stem"), get(r, "cs-method"))] += 1
    for (u, m), n in cand.most_common(8):
        print(f"    {n:>4}x {m:<5} {u}")
    if not cand:
        print("    nenhum")

    # --- CSV timeline
    saida = Path(args.saida)
    saida.mkdir(parents=True, exist_ok=True)
    arq_csv = saida / "linha_do_tempo_iis.csv"
    with arq_csv.open("w", newline="", encoding="utf-8") as f:
        w = csv.writer(f)
        w.writerow(["hora_utc", "ip", "metodo", "uri", "query", "status", "user_agent", "suspeito", "arquivo_log"])
        for r in regs:
            texto = get(r, "cs-uri-stem") + "?" + get(r, "cs-uri-query", padrao="")
            sus = "; ".join(n for n, rx in ASSINATURAS.items() if rx.search(texto))
            if get(r, "c-ip") == alvo or sus:
                w.writerow([r["_ts"], get(r, "c-ip"), get(r, "cs-method"), get(r, "cs-uri-stem"),
                            get(r, "cs-uri-query"), get(r, "sc-status"), get(r, "cs(User-Agent)"), sus, r["_arquivo"]])
    print(f"\n[6] CSV gravado: {arq_csv}")
    print("    (Abra no Excel/Timeline Explorer. Lembre: horário UTC.)\n")


if __name__ == "__main__":
    main()
