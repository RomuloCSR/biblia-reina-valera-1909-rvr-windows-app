#!/usr/bin/env python3
"""Biblia Reina-Valera 1909 - App Windows 1.0: confere, versículo por versículo, que ui/dados/biblia.js
é igual ao texto da fonte (byte a byte). Confere de dois jeitos independentes:
  1. com o VPL (texto/rv1909-ortografia-actualizada_vpl.txt, a fonte do gerador e do site);
  2. com os 66 JSON (texto/json/NN-XXX.json, outra cópia do mesmo projeto).
E confere que a pasta de cada livro (link do Copiar/Enviar) é a mesma do site (libros-urls.tsv).
Uso (WSL):  python3 -B ferramentas/conferir_dados.py
Saída final: "RESULTADO: OK, iguais" ou "RESULTADO: FALHOU".
"""
import glob
import json
import os
import re
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
APP = os.path.dirname(AQUI)  # raiz deste repositorio
VPL = os.path.join(APP, "texto", "rv1909-ortografia-actualizada_vpl.txt")
JSONS = os.path.join(APP, "texto", "json")
DADOS = os.path.join(APP, "ui", "dados", "biblia.js")
URLS_SITE = os.path.join(AQUI, "libros-urls.tsv")  # copia de _docs/libros-urls.tsv do site


def main():
    with open(DADOS, "rb") as fh:
        js = fh.read().decode("utf-8")
    ini = js.index("window.BIBLIA = ") + len("window.BIBLIA = ")
    app = json.loads(js[ini:js.rindex(";")])["livros"]
    erros = []
    if len(app) != 66:
        erros.append(f"livros no app: {len(app)}")

    # 1. VPL, na ordem do arquivo (os livros vêm na mesma ordem dos 66 do app)
    with open(VPL, "rb") as fh:
        linhas = fh.read().decode("utf-8").split("\n")
    if linhas and linhas[-1] == "":
        linhas.pop()
    ordem, total, vazios = [], 0, 0
    for linha in linhas:
        m = re.match(r"^(\w{3}) (\d+):(\d+) (.*)$", linha)
        if not m:
            erros.append("linha VPL fora do formato")
            continue
        cod, c, v, t = m.group(1), int(m.group(2)), int(m.group(3)), m.group(4)
        if cod not in ordem:
            ordem.append(cod)
        i = ordem.index(cod)
        total += 1
        if not t.strip():
            vazios += 1
        try:
            if app[i]["c"][c - 1][v - 1] != t:
                erros.append(f"VPL {cod} {c}:{v} texto diferente")
        except IndexError:
            erros.append(f"VPL {cod} {c}:{v} falta no app")
    n_app = sum(len(c) for l in app for c in l["c"])
    caps = sum(len(l["c"]) for l in app)
    if n_app != total:
        erros.append(f"versículos: VPL={total} app={n_app}")

    # 2. JSON
    arquivos = sorted(glob.glob(os.path.join(JSONS, "[0-9][0-9]-*.json")))
    if len(arquivos) != 66:
        erros.append(f"json: {len(arquivos)} arquivos")
    total_json = 0
    for i, arq in enumerate(arquivos[:66]):
        with open(arq, "rb") as fh:
            dados = json.loads(fh.read().decode("utf-8"))
        if sum(len(c) for c in app[i]["c"]) != len(dados):
            erros.append(f"{os.path.basename(arq)}: número de versículos diferente")
        for d in dados:
            total_json += 1
            try:
                if app[i]["c"][int(d["cap"]) - 1][int(d["vers"]) - 1] != d["texto"]:
                    erros.append(f"JSON {os.path.basename(arq)} {d['cap']}:{d['vers']} texto diferente")
            except IndexError:
                erros.append(f"JSON {os.path.basename(arq)} {d['cap']}:{d['vers']} falta no app")

    # 3. Nome e pasta do livro iguais ao site
    with open(URLS_SITE, encoding="utf-8") as fh:
        tab = fh.read().splitlines()[1:]
    for i, ln in enumerate(tab):
        partes = ln.split("\t")
        if i < len(app) and (app[i]["n"] != partes[1] or app[i]["s"] != partes[2].rstrip("/")):
            erros.append(f"livro {i + 1}: app={app[i]['n']}/{app[i]['s']} site={partes[1]}/{partes[2]}")
    print(f"nomes e pastas conferidos com o site: {len(tab)} livros")
    print(f"livros={len(app)} capitulos={caps} versiculos VPL={total} JSON={total_json} (sem texto na fonte: {vazios})")
    for e in erros[:30]:
        print("ERRO:", e)
    ok = not erros and total == 31102 and total_json == 31102 and caps == 1189 and vazios == 18
    print("RESULTADO: OK, iguais" if ok else "RESULTADO: FALHOU")
    sys.exit(0 if ok else 1)


if __name__ == "__main__":
    main()
