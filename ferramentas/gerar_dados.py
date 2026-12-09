#!/usr/bin/env python3
"""Biblia Reina-Valera 1909 - App Windows 1.0: genera ui/dados/biblia.js.

Fuente única (solo lectura): texto/rv1909-ortografia-actualizada_vpl.txt, en este mismo repositorio
(un versículo por línea: "GEN 1:1 texto"; 31 102 líneas, 18 versículos vacíos en la fuente).
Nombres de los libros en español: ferramentas/livros_es.py (copia del sitio).
El texto se copia tal cual, sin ningún cambio.
Uso (WSL):  python3 -B ferramentas/gerar_dados.py
Después ejecute conferir_dados.py (tiene que dar "RESULTADO: OK, iguais").
"""
import json
import os
import re
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
APP = os.path.dirname(AQUI)  # raiz deste repositorio
sys.path.insert(0, AQUI)
from livros_es import LIVROS, slug  # noqa: E402

VPL = os.path.join(APP, "texto", "rv1909-ortografia-actualizada_vpl.txt")
SAIDA = os.path.join(APP, "ui", "dados", "biblia.js")


def ler():
    versos = {}
    with open(VPL, "rb") as fh:
        linhas = fh.read().decode("utf-8").split("\n")
    if linhas and linhas[-1] == "":
        linhas.pop()
    if len(linhas) != 31102:
        sys.exit(f"esperava 31102 linhas, achei {len(linhas)}")
    for n, linha in enumerate(linhas, 1):
        m = re.match(r"^(\w{3}) (\d+):(\d+) (.*)$", linha)
        if not m:
            sys.exit(f"linha {n} fora do formato VPL")
        cap = versos.setdefault(m.group(1), {}).setdefault(int(m.group(2)), {})
        if int(m.group(3)) in cap:
            sys.exit(f"versículo repetido na linha {n}")
        cap[int(m.group(3))] = m.group(4)
    livros = []
    for _n, _pt, cod, nome, _ref in LIVROS:
        caps = versos.pop(cod)
        if sorted(caps) != list(range(1, len(caps) + 1)):
            sys.exit(f"{cod}: capítulos faltando")
        lista = []
        for c in sorted(caps):
            vs = caps[c]
            if sorted(vs) != list(range(1, len(vs) + 1)):
                sys.exit(f"{cod}: versículos fora de ordem no capítulo {c}")
            lista.append([vs[v] for v in sorted(vs)])
        livros.append({"n": nome, "s": slug(nome), "c": lista})
    if versos:
        sys.exit("códigos VPL sem livro: " + ", ".join(versos))
    return livros


def main():
    livros = ler()
    os.makedirs(os.path.dirname(SAIDA), exist_ok=True)
    partes = [json.dumps(l, ensure_ascii=False, separators=(",", ":")) for l in livros]
    texto = ("/* Biblia Reina-Valera 1909 (ortografía actualizada). GERADO por ferramentas/gerar_dados.py\n"
             "   a partir de texto/rv1909-ortografia-actualizada_vpl.txt. Não edite à mão. */\n"
             "window.BIBLIA = {\"livros\":[\n" + ",\n".join(partes) + "\n]};\n")
    with open(SAIDA, "wb") as fh:
        fh.write(texto.encode("utf-8"))
    n = sum(len(cap) for l in livros for cap in l["c"])
    caps = sum(len(l["c"]) for l in livros)
    print(f"gerado {SAIDA}: livros={len(livros)} capitulos={caps} versiculos={n}")


if __name__ == "__main__":
    main()
