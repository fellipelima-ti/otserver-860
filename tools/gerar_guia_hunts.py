#!/usr/bin/env python3
"""
FolgaOt - gera data/lib/core/folgaot_hunts.lua (definicao das hunts do guia de hunts do site).

Hunts:
  - as do !tp (data/scripts/helblazer/teleports.lua): regiao de RAIO sqm em volta do destino, do andar -2 ao +2;
  - as hunts VIP (tools/criar_hunts.py): o retangulo de cada caverna, andares 8 a 11.
Para cada hunt conta os monstros dos spawns (data/world/forgotten-spawn.xml) dentro da regiao.
O servidor (data/scripts/helblazer/guia_hunts.lua) usa as regioes para medir experiencia e lucro por hora
de verdade e grava tudo para a pagina Hunts do site.

Uso: python3 tools/gerar_guia_hunts.py
"""
import os
import re
import sys
from collections import Counter

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
os.chdir(RAIZ)
sys.path.insert(0, os.path.join(RAIZ, "tools"))
import criar_hunts  # noqa: E402

RAIO = 40


def hunts_tp():
    t = open("data/scripts/helblazer/teleports.lua", encoding="latin-1").read()
    bloco = t[t.index("HELBLAZER_DESTINOS = {"):]
    bloco = bloco[:bloco.index("\n}")]
    out = []
    for m in re.finditer(r'nome = "([^"]+)",\s*pos = Position\((\d+), (\d+), (\d+)\),\s*level = (\d+)', bloco):
        nome, x, y, z, lv = m.group(1), int(m.group(2)), int(m.group(3)), int(m.group(4)), int(m.group(5))
        out.append({
            "nome": nome.capitalize(), "tipo": "tp", "level": lv, "como": "!tp " + nome,
            "x0": x - RAIO, "y0": y - RAIO, "x1": x + RAIO, "y1": y + RAIO, "z0": max(0, z - 2), "z1": min(15, z + 2),
        })
    return out


def hunts_vip():
    out = []
    for h in criar_hunts.HUNTS:
        out.append({
            "nome": h["nome"], "tipo": "vip", "level": h["level"], "como": "portais em volta de Rhyves (cidade VIP)",
            "x0": h["x0"], "y0": h["y0"], "x1": h["x0"] + h["w"] - 1, "y1": h["y0"] + h["h"] - 1,
            "z0": min(h["andares"]), "z1": max(h["andares"]),
        })
    return out


def monstros_por_hunt(hunts):
    spawn = open("data/world/forgotten-spawn.xml", encoding="latin-1").read()
    contagem = [Counter() for _ in hunts]
    for m in re.finditer(r'<spawn centerx="(\d+)" centery="(\d+)" centerz="(\d+)"[^>]*>(.*?)</spawn>', spawn, re.S):
        cx, cy = int(m.group(1)), int(m.group(2))
        for b in re.finditer(r'<monster name="([^"]+)" x="(-?\d+)" y="(-?\d+)" z="(\d+)"', m.group(4)):
            x, y, z = cx + int(b.group(2)), cy + int(b.group(3)), int(b.group(4))
            for i, h in enumerate(hunts):
                if h["x0"] <= x <= h["x1"] and h["y0"] <= y <= h["y1"] and h["z0"] <= z <= h["z1"]:
                    contagem[i][b.group(1)] += 1
                    break
    return contagem


def lua_str(s):
    return '"' + s.replace("\\", "\\\\").replace('"', '\\"') + '"'


def main():
    hunts = hunts_tp() + hunts_vip()
    cont = monstros_por_hunt(hunts)
    linhas = [
        "-- FolgaOt: hunts do guia de hunts (gerado por tools/gerar_guia_hunts.py; nao edite a mao)",
        "-- regiao: x0..x1, y0..y1, andares z0..z1; monstros = {nome, quantidade nos spawns}",
        "FOLGAOT_HUNTS = {",
    ]
    for h, c in zip(hunts, cont):
        mons = ", ".join("{%s, %d}" % (lua_str(n), q) for n, q in c.most_common())
        linhas.append("\t{nome = %s, tipo = %s, level = %d, como = %s, x0 = %d, y0 = %d, x1 = %d, y1 = %d, z0 = %d, z1 = %d,\n\t\tmonstros = {%s}}," % (
            lua_str(h["nome"]), lua_str(h["tipo"]), h["level"], lua_str(h["como"]),
            h["x0"], h["y0"], h["x1"], h["y1"], h["z0"], h["z1"], mons))
        print("%-28s level %4d  %3d monstros: %s" % (h["nome"], h["level"], sum(c.values()), ", ".join(n for n, _ in c.most_common(4))))
    linhas.append("}")
    open("data/lib/core/folgaot_hunts.lua", "w", encoding="latin-1").write("\n".join(linhas) + "\n")
    print("gravado data/lib/core/folgaot_hunts.lua (%d hunts)" % len(hunts))


if __name__ == "__main__":
    main()
