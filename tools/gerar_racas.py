#!/usr/bin/env python3
"""
FolgaOt - tabela das racas do Tibia (para as janelas oficiais da Cyclopedia: Bestiario, Charms e Bosstiary).

Le os monstros do Canary (data-otservbr-global/monster/**.lua): raceId do Tibia, classe do bestiario, estrelas,
ocorrencia, lugares, e o bossRaceId/raridade dos bosses. Grava data/lib/core/folgaot_racas.lua:
  FOLGAOT_RACAS[nome minusculo] = {r = raceId, c = "Dragon", s = estrelas, o = ocorrencia, l = "lugares"}
  FOLGAOT_RACAS_BOSS[nome minusculo] = {r = bossRaceId, k = raridade (0 bane, 1 archfoe, 2 nemesis)}
O cliente acha o desenho e o nome pela raceId (staticdata do Tibia 15).

Uso: python3 tools/gerar_racas.py [pasta do canary]   (padrao /home/user/opentibiabr/canary)
"""
import glob
import os
import re
import sys

CANARY = sys.argv[1] if len(sys.argv) > 1 else '/home/user/opentibiabr/canary'
SAIDA = 'data/lib/core/folgaot_racas.lua'
RARIDADE = {'RARITY_BANE': 0, 'RARITY_ARCHFOE': 1, 'RARITY_NEMESIS': 2}


def lua_str(s):
	return '"' + s.replace('\\', '\\\\').replace('"', '\\"').replace('\n', ' ') + '"'


def main():
	racas, bosses = {}, {}
	for f in glob.glob(os.path.join(CANARY, 'data-otservbr-global/monster/**/*.lua'), recursive=True):
		t = open(f, encoding='utf-8', errors='replace').read()
		m = re.search(r'Game\.createMonsterType\("([^"]+)"', t)
		if not m:
			continue
		nome = m.group(1).lower()
		r = re.search(r'monster\.raceId\s*=\s*(\d+)', t)
		b = re.search(r'monster\.Bestiary\s*=\s*\{(.*?)\n\}', t, re.S)
		if r and b:
			bl = b.group(1)
			g = lambda k, d='': (re.search(k + r'\s*=\s*"?([^",\n]*)', bl) or [None, d])[1]
			loc = re.search(r'Locations\s*=\s*"(.*?)"\s*,?\s*(?:\n|$)', bl, re.S)
			lugares = re.sub(r'\\z\s*', '', loc.group(1)) if loc else ''
			racas[nome] = {'r': int(r.group(1)), 'c': g('class').strip(), 's': int(g('Stars', '0') or 0),
				'o': int(g('Occurrence', '0') or 0), 'l': re.sub(r'\s+', ' ', lugares).strip()}
		bo = re.search(r'monster\.bosstiary\s*=\s*\{(.*?)\}', t, re.S)
		if bo:
			bid = re.search(r'bossRaceId\s*=\s*(\d+)', bo.group(1))
			rar = re.search(r'bossRace\s*=\s*(RARITY_\w+)', bo.group(1))
			if bid:
				bosses[nome] = {'r': int(bid.group(1)), 'k': RARIDADE.get(rar.group(1) if rar else '', 0)}
	with open(SAIDA, 'w', encoding='utf-8') as o:
		o.write('-- FolgaOt: racas do Tibia (gerado por tools/gerar_racas.py; nao edite a mao)\n')
		o.write('FOLGAOT_RACAS = {\n')
		for n in sorted(racas):
			d = racas[n]
			o.write('\t[%s] = {r = %d, c = %s, s = %d, o = %d, l = %s},\n' % (lua_str(n), d['r'], lua_str(d['c']), d['s'], d['o'], lua_str(d['l'])))
		o.write('}\nFOLGAOT_RACAS_BOSS = {\n')
		for n in sorted(bosses):
			o.write('\t[%s] = {r = %d, k = %d},\n' % (lua_str(n), bosses[n]['r'], bosses[n]['k']))
		o.write('}\n')
	print('%d racas do bestiario, %d bosses -> %s' % (len(racas), len(bosses), SAIDA))


if __name__ == '__main__':
	main()
