#!/usr/bin/env python3
"""
FolgaOt - traz do mapa do Canary as hunts que ficaram "no ar" (andares de cima sem o terreo embaixo).

Uso (na pasta do servidor, com o servidor desligado):
  python3 tools/importar_hunts_canary.py <otservbr.otbm do Canary> <mapa original antes do Canary> [margem] [--caixas x0,y0,x1,y1;...] [--spawns <pasta do canary>] [--andares 13-15]

Sem --caixas as regioes sao os grupos de spawns sem piso; com --caixas, as caixas dadas (mais a margem).
Com --spawns, poe no forgotten-spawn.xml (entre os marcadores "SPAWNS CANARY REGIOES") os monstros do Canary dessas
regioes cujo piso agora existe e que nao tem monstro nosso a ate 2 sqm.

O nosso terreo (andar 7) em varias regioes ainda e o do mapa original (mar ou terreno generico), onde o Tibia atual
tem ilha, montanha ou construcao (Falcon Bastion, Asura Palace, Okolnir...). Os andares de cima do Canary nessas
regioes foram tirados como "fantasmas" e os spawns de la ficaram sem piso.
Para cada grupo de spawns sem piso:
  - regiao = caixa em volta dos spawns + margem (padrao 30 sqm);
  - andar 7: piso que ainda e igual ao do mapa original vira o piso do Canary (pisos que nos mudamos ficam);
  - andares 0 a 6: pisos do Canary onde nao temos nada, so em cima de terreo que agora e igual ao do Canary;
  - andares 8 a 15: pisos do Canary onde nao temos nada;
  - pisos de casa do nosso mapa nunca mudam.
Ids traduzidos para o nosso servidor; chao que o cliente nao desenha vira "dirt floor" (351).
Depois: xz -T0 -6 -k -f data/world/forgotten.otbm
"""
import re
import struct
import sys
from collections import defaultdict

sys.path.insert(0, __file__.rsplit('/', 1)[0])
from estender_itens import ler_otb  # noqa: E402
from consultar_tiles import ler_tiles, carregar_flags, _props, _pular  # noqa: E402
from otbm_escrita import Area, editar_mapa  # noqa: E402
from consertar_escadas import acrescentar  # noqa: E402

MAPA = 'data/world/forgotten.otbm'
SPAWN = 'data/world/forgotten-spawn.xml'
CHAO_PADRAO = 351
T_HOUSETILE = 14


def spawns_sem_piso():
	t = open(SPAWN, encoding='latin-1').read()
	pos = []
	for m in re.finditer(r'<spawn centerx="(\d+)" centery="(\d+)" centerz="(\d+)"[^>]*>(.*?)</spawn>', t, re.S):
		cx, cy = int(m.group(1)), int(m.group(2))
		for mm in re.finditer(r'<monster [^>]*?x="(-?\d+)" y="(-?\d+)" z="(\d+)"', m.group(4)):
			pos.append((cx + int(mm.group(1)), cy + int(mm.group(2)), int(mm.group(3))))
	nosso = ler_tiles(MAPA, set(pos))
	return [p for p in pos if p not in nosso]


def grupos(pos, dist=25):
	gs = []
	for x, y, z in pos:
		junto = [g for g in gs if any(abs(x - a) <= dist and abs(y - b) <= dist for a, b in g)]
		novo = [(x, y)]
		for g in junto:
			novo += g
			gs.remove(g)
		gs.append(novo)
	return gs


def casas(caminho, caixas):
	"""Posicoes (x, y, z) dos pisos de casa dentro das caixas."""
	d = open(caminho, 'rb').read()
	out = set()
	p = 6
	_, p = _props(d, p)
	p += 2
	_, p = _props(d, p)
	while d[p] == START:
		if d[p + 1] != 4:
			p = _pular(d, p)
			continue
		p += 2
		pr, p = _props(d, p)
		bx, by, bz = struct.unpack('<HHB', pr[:5])
		dentro = any(c[0] - 256 <= bx <= c[2] and c[1] - 256 <= by <= c[3] for c in caixas)
		while d[p] == START:
			if not dentro:
				p = _pular(d, p)
				continue
			tt = d[p + 1]
			ini = p
			p += 2
			pr, _ = _props(d, p)
			if tt == T_HOUSETILE:
				out.add((bx + pr[0], by + pr[1], bz))
			p = _pular(d, ini)
		p += 1
	return out


START = 0xFE


def opcao(nome):
	if nome in sys.argv:
		i = sys.argv.index(nome)
		v = sys.argv[i + 1]
		del sys.argv[i:i + 2]
		return v
	return None


def nomes_monstros():
	nomes = set()
	for m in re.finditer(r'<monster name="([^"]+)"', open('data/monster/monsters.xml', encoding='latin-1').read()):
		nomes.add(m.group(1).lower())
	import os
	for raiz, _, fs in os.walk('data/scripts/monsters'):
		for f in fs:
			if f.endswith('.lua'):
				for m in re.finditer(r'createMonsterType\("([^"]+)"', open(os.path.join(raiz, f), encoding='latin-1', errors='replace').read()):
					nomes.add(m.group(1).lower())
	return nomes


def por_spawns(canary, caixas, flags, andares=range(16), marcador="SPAWNS CANARY REGIOES"):
	t = open(canary + '/data-otservbr-global/world/otservbr-monster.xml', encoding='utf-8').read()
	conhecidos = nomes_monstros()
	mons = []
	for m in re.finditer(r'<monster centerx="(\d+)" centery="(\d+)" centerz="(\d+)"[^>]*>(.*?)</monster>', t, re.S):
		cx, cy = int(m.group(1)), int(m.group(2))
		for mm in re.finditer(r'name="([^"]+)" x="(-?\d+)" y="(-?\d+)" z="(\d+)"(?: spawntime="(\d+)")?', m.group(4)):
			p = (cx + int(mm.group(2)), cy + int(mm.group(3)), int(mm.group(4)))
			if p[2] in andares and any(c[0] <= p[0] <= c[2] and c[1] <= p[1] <= c[3] for c in caixas) and mm.group(1).lower() in conhecidos:
				mons.append((mm.group(1), p, int(mm.group(5) or 60)))
	sp = open(SPAWN, encoding='latin-1').read()
	sp = re.sub(r'\n?\t<!-- ' + re.escape(marcador) + r' INICIO -->.*?<!-- ' + re.escape(marcador) + r' FIM -->', '', sp, flags=re.S)
	nossos = set()
	for m in re.finditer(r'<spawn centerx="(\d+)" centery="(\d+)" centerz="(\d+)"[^>]*>(.*?)</spawn>', sp, re.S):
		cx, cy = int(m.group(1)), int(m.group(2))
		for mm in re.finditer(r'<monster [^>]*?x="(-?\d+)" y="(-?\d+)" z="(\d+)"', m.group(4)):
			nossos.add((cx + int(mm.group(1)), cy + int(mm.group(2)), int(mm.group(3))))
	tiles = ler_tiles(MAPA, {p for _, p, _ in mons})
	from consultar_tiles import andavel
	linhas = []
	for nome, p, tempo in mons:
		if p not in tiles or not andavel(tiles[p], flags):
			continue
		if any((p[0] + dx, p[1] + dy, p[2]) in nossos for dx in range(-2, 3) for dy in range(-2, 3)):
			continue
		nossos.add(p)
		linhas.append('\t<spawn centerx="%d" centery="%d" centerz="%d" radius="1">\n\t\t<monster name="%s" x="0" y="0" z="%d" spawntime="%d" />\n\t</spawn>'
			% (p[0], p[1], p[2], nome, p[2], tempo))
	i = sp.rfind('</spawns>')
	sp = sp[:i].rstrip() + '\n\t<!-- ' + marcador + ' INICIO -->\n' + '\n'.join(linhas) + '\n\t<!-- ' + marcador + ' FIM -->\n' + sp[i:]
	open(SPAWN, 'w', encoding='latin-1').write(sp)
	print('spawns do Canary acrescentados: %d' % len(linhas))


def main():
	caixas_arg = opcao('--caixas')
	canary_dir = opcao('--spawns')
	marcador = opcao('--marcador') or 'SPAWNS CANARY REGIOES'  # cada rodada com o seu (para nao apagar a anterior)
	andares_arg = opcao('--andares')  # ex.: 13-15 (so esses andares; o terreo so muda se 7 estiver na faixa)
	z_de, z_ate = (int(v) for v in andares_arg.split('-')) if andares_arg else (0, 15)
	ANDARES = range(z_de, z_ate + 1)
	canary_mapa, original = sys.argv[1], sys.argv[2]
	margem = int(sys.argv[3]) if len(sys.argv) > 3 else 30
	_, _, c2s, _ = ler_otb('data/items/items.otb')
	flags = carregar_flags('data/items/items.otb')

	caixas = []
	if caixas_arg:
		for c in caixas_arg.split(';'):
			x0, y0, x1, y1 = map(int, c.split(','))
			caixas.append((x0 - margem, y0 - margem, x1 + margem, y1 + margem))
	else:
		faltam = spawns_sem_piso()
		for g in grupos(faltam):
			if len(g) < 3:
				continue
			xs, ys = [a for a, b in g], [b for a, b in g]
			caixas.append((min(xs) - margem, min(ys) - margem, max(xs) + margem, max(ys) + margem))
		print('spawns sem piso: %d' % len(faltam))
	print('regioes: %d' % len(caixas), flush=True)

	pos = set()
	for x0, y0, x1, y1 in caixas:
		for x in range(x0, x1 + 1):
			for y in range(y0, y1 + 1):
				for z in ANDARES:
					pos.add((x, y, z))
	nosso = ler_tiles(MAPA, pos)
	canary = ler_tiles(canary_mapa, pos)
	antigo = ler_tiles(original, {p for p in pos if p[2] == 7})
	de_casa = casas(MAPA, caixas)

	def traduzir(ids):
		chao, itens = None, []
		for i, cid in enumerate(ids):
			sid = c2s.get(cid)
			if i == 0:
				chao = sid if sid and flags.get(sid, (0, 0))[0] == 1 else CHAO_PADRAO
				if sid and flags.get(sid, (0, 0))[0] != 1:
					itens.append(sid)
			elif sid:
				itens.append(sid)
		return chao, itens

	area = Area()
	trocar7 = set()
	terreo_canary = set()
	for x0, y0, x1, y1 in (caixas if 7 in ANDARES else []):
		for x in range(x0, x1 + 1):
			for y in range(y0, y1 + 1):
				p = (x, y, 7)
				if p not in canary:
					continue
				chao, itens = traduzir(canary[p])
				if p in de_casa:
					continue
				if nosso.get(p) == [chao] + itens:
					terreo_canary.add((x, y))
				elif p not in nosso or nosso[p] == antigo.get(p):
					if p in nosso:
						trocar7.add(p)
					area.chao(*p, chao)
					for i in itens:
						area.item(*p, i)
					terreo_canary.add((x, y))
	cima = baixo = 0
	for p, ids in canary.items():
		if p[2] == 7 or p in nosso or p in de_casa or p in area.tiles:
			continue
		if p[2] < 7 and (p[0], p[1]) not in terreo_canary:
			continue
		chao, itens = traduzir(ids)
		area.chao(*p, chao)
		for i in itens:
			area.item(*p, i)
		if p[2] < 7:
			cima += 1
		else:
			baixo += 1
	print('terreo trocado pelo do Canary: %d; terreo novo: %d; andares de cima: %d; subsolo novo: %d; pisos de casa mantidos: %d'
		% (len(trocar7), sum(1 for p in area.tiles if p[2] == 7) - len(trocar7), cima, baixo, len(de_casa)), flush=True)
	if area.tiles:
		if trocar7:
			editar_mapa(MAPA, remover_pisos=trocar7)
		acrescentar(MAPA, area)
		print('mapa gravado')
	if canary_dir:
		por_spawns(canary_dir, caixas, flags, ANDARES, marcador)


if __name__ == '__main__':
	main()
