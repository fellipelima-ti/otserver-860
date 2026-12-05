#!/usr/bin/env python3
"""
FolgaOt - lista do Bosstiary (data/scripts/helblazer/bosstiario.lua).

Uso (na pasta do servidor):  python3 tools/gerar_bosstiario.py <pasta do canary>

Le os monstros do Canary que tem "monster.bosstiary" (bossRace = RARITY_BANE / ARCHFOE / NEMESIS) e grava
data/lib/core/helblazer_bosstiario.lua so com os que existem no servidor (data/monster/monsters.xml e data/scripts/monsters).
Classe: 1 = bane, 2 = archfoe, 3 = nemesis.
"""
import os
import re
import sys

SAIDA = 'data/lib/core/helblazer_bosstiario.lua'
CLASSE = {'RARITY_BANE': 1, 'RARITY_ARCHFOE': 2, 'RARITY_NEMESIS': 3}


def main():
    canary = sys.argv[1]
    nossos = {n.lower(): n for n in re.findall(r'<monster name="([^"]+)"', open('data/monster/monsters.xml', encoding='latin-1').read())}
    for raiz, _, arquivos in os.walk('data/scripts/monsters'):
        for a in arquivos:
            if a.endswith('.lua'):
                for n in re.findall(r'createMonsterType\("([^"]+)"', open(os.path.join(raiz, a), encoding='latin-1').read()):
                    nossos[n.lower()] = n
    achados = {}
    for base in ('data-otservbr-global/monster', 'data-canary/monster'):
        for raiz, _, arquivos in os.walk(os.path.join(canary, base)):
            for a in arquivos:
                if not a.endswith('.lua'):
                    continue
                t = open(os.path.join(raiz, a), encoding='utf-8', errors='replace').read()
                m = re.search(r'createMonsterType\("([^"]+)"', t)
                r = re.search(r'bossRace\s*=\s*(RARITY_\w+)', t)
                if m and r and r.group(1) in CLASSE and m.group(1).lower() in nossos:
                    achados[m.group(1).lower()] = CLASSE[r.group(1)]
    with open(SAIDA, 'w', encoding='latin-1') as f:
        f.write('-- FolgaOt: bosses do Bosstiary (gerado por tools/gerar_bosstiario.py)\n')
        f.write('-- [nome minusculo] = classe (1 bane, 2 archfoe, 3 nemesis)\n')
        f.write('HELBLAZER_BOSSTIARIO = {\n')
        for n in sorted(achados):
            f.write('\t[%s] = %d,\n' % ('"' + n.replace('\\', '\\\\').replace('"', '\\"') + '"', achados[n]))
        f.write('}\n')
    c = [list(achados.values()).count(i) for i in (1, 2, 3)]
    print('bosses: %d (bane %d, archfoe %d, nemesis %d)' % (len(achados), *c))


if __name__ == '__main__':
    main()
