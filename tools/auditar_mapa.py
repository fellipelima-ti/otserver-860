#!/usr/bin/env python3
"""
FolgaOt - procura bugs no mapa inteiro (data/world/forgotten.otbm) e grava um relatorio.

Uso (na pasta do servidor):  python3 tools/auditar_mapa.py [Tibia.dat do cliente] [--json saida.json]

Confere:
  - teleportes: destino sem piso, sem chao ou bloqueado;
  - escadas/buracos (floorchange): sem piso do outro lado ou com saida bloqueada;
  - itens que o servidor nao conhece (items.otb) e itens sem desenho no cliente (Tibia.dat);
  - spawns de monstros e NPCs fora do mapa, em parede, agua ou protection zone;
  - templos das cidades sem piso andavel;
  - unique ids repetidos.
Grava docs/auditoria_mapa.md (resumo por problema, com as posicoes agrupadas pela cidade mais perto).
"""
import json
import math
import re
import struct
import sys
import xml.etree.ElementTree as ET
from collections import defaultdict

sys.path.insert(0, __file__.rsplit('/', 1)[0])
from consultar_tiles import carregar_flags  # noqa: E402
from estender_itens import ler_otb  # noqa: E402

MAPA = 'data/world/forgotten.otbm'
ESC, START, END = 0xFD, 0xFE, 0xFF
F_BLOCKSOLID, F_FLOORDOWN = 1 << 0, 1 << 8  # items.otb: FLAG_BLOCK_SOLID e FLAG_FLOORCHANGEDOWN
GRUPO_GROUND, GRUPO_SPLASH, GRUPO_FLUID = 1, 11, 12
TILE_PZ = 1


def props(d, p):
	out = bytearray()
	while True:
		b = d[p]
		if b == ESC:
			out.append(d[p + 1])
			p += 2
		elif b in (START, END):
			return bytes(out), p
		else:
			out.append(b)
			p += 1


def pular(d, p):
	prof = 0
	while True:
		b = d[p]
		if b == ESC:
			p += 2
			continue
		if b == START:
			prof += 1
		elif b == END:
			prof -= 1
			if prof == 0:
				return p + 1
		p += 1


def attrs_item(pr, i):
	"""Le os atributos de um item (a partir de pr[i]); devolve {nome: valor} com os que importam."""
	out = {}
	n = len(pr)
	while i < n:
		a = pr[i]
		i += 1
		if a == 4 and i + 2 <= n:
			out['aid'] = struct.unpack('<H', pr[i:i + 2])[0]
			i += 2
		elif a == 5 and i + 2 <= n:
			out['uid'] = struct.unpack('<H', pr[i:i + 2])[0]
			i += 2
		elif a in (6, 7, 19) and i + 2 <= n:
			ln = struct.unpack('<H', pr[i:i + 2])[0]
			i += 2 + ln
		elif a == 8 and i + 5 <= n:
			out['tele'] = struct.unpack('<HHB', pr[i:i + 5])
			i += 5
		elif a == 10 and i + 2 <= n:
			out['depot'] = struct.unpack('<H', pr[i:i + 2])[0]
			i += 2
		elif a in (14, 15, 17) :
			i += 1
		elif a in (16, 18, 20, 21):
			i += 4
		elif a == 22:
			i += 2
		else:
			break
	return out


def _k(x, y, z):
	return x | (y << 16) | (z << 32)


class Pisos:
	"""Mapa em memoria, leve: so os pisos que interessam (escada, buraco, teleporte, unique id, item estranho) ficam
	inteiros; dos outros 20 milhoes guarda so se tem chao, se bloqueia e se e protection zone (numeros, nao tuplas).
	get(pos) devolve (flags do tile, [(id, attrs)], casa) como antes: para os pisos simples, ids de mentira com as
	flags certas (CHAO_OK / SOLIDO)."""
	CHAO_OK, SOLIDO = -1, -2

	def __init__(self):
		self.info, self.chao, self.bloq, self.pz, self.total = {}, set(), set(), set(), 0

	def __len__(self):
		return self.total

	def get(self, pos):
		t = self.info.get(pos)
		if t is not None:
			return t
		k = _k(*pos)
		if k not in self.chao:
			return None
		itens = [(Pisos.CHAO_OK, {})] + ([(Pisos.SOLIDO, {})] if k in self.bloq else [])
		return (TILE_PZ if k in self.pz else 0, itens, False)

	def items(self):
		return self.info.items()


def ler_mapa(interessa, flags):
	"""Percorre o mapa: devolve (Pisos, cidades). interessa(itens) diz se o piso fica guardado inteiro."""
	d = open(MAPA, 'rb').read()
	tiles = Pisos()
	cidades = []
	p = 4 + 2
	_, p = props(d, p)  # raiz
	p += 2
	_, p = props(d, p)  # map data
	while d[p] == START:
		tipo = d[p + 1]
		if tipo == 12:  # towns
			p += 2
			_, p = props(d, p)
			while d[p] == START:
				p += 2
				pr, p = props(d, p)
				tid = struct.unpack('<I', pr[:4])[0]
				ln = struct.unpack('<H', pr[4:6])[0]
				nome = pr[6:6 + ln].decode('latin-1')
				x, y, z = struct.unpack('<HHB', pr[6 + ln:11 + ln])
				cidades.append((tid, nome, (x, y, z)))
				p = pular(d, p - 0) if d[p] == START else p + 1
			p += 1
			continue
		if tipo != 4:
			p = pular(d, p)
			continue
		p += 2
		pr, p = props(d, p)
		bx, by, bz = struct.unpack('<HHB', pr[:5])
		while d[p] == START:
			ttipo = d[p + 1]
			p += 2
			pr, p = props(d, p)
			x, y = bx + pr[0], by + pr[1]
			casa = ttipo == 14
			i = 2 + (4 if casa else 0)
			fl = 0
			itens = []
			while i < len(pr):
				a = pr[i]
				i += 1
				if a == 3:
					fl = struct.unpack('<I', pr[i:i + 4])[0]
					i += 4
				elif a == 9:
					itens.append((struct.unpack('<H', pr[i:i + 2])[0], {}))
					i += 2
				else:
					break
			while d[p] == START:
				if d[p + 1] == 6:
					ip = p + 2
					ipr, ip = props(d, ip)
					itens.append((struct.unpack('<H', ipr[:2])[0], attrs_item(ipr, 2)))
					p = pular(d, p)
				else:
					p = pular(d, p)
			p += 1
			tiles.total += 1
			pos = (x, y, bz)
			if itens and interessa(itens):
				tiles.info[pos] = (fl, itens, casa)
			elif itens and flags.get(itens[0][0], (0, 0))[0] == GRUPO_GROUND:
				k = _k(*pos)
				tiles.chao.add(k)
				if any(flags.get(iid, (0, 0))[1] & F_BLOCKSOLID for iid, _ in itens):
					tiles.bloq.add(k)
				if fl & TILE_PZ:
					tiles.pz.add(k)
		p += 1
	return tiles, cidades


def main():
	dat = sys.argv[1] if len(sys.argv) > 1 and not sys.argv[1].startswith('--') else None
	saida_json = sys.argv[sys.argv.index('--json') + 1] if '--json' in sys.argv else None
	flags = carregar_flags('data/items/items.otb')
	_, _, cid_sid, _ = ler_otb('data/items/items.otb')
	sid_cid = {s: c for c, s in cid_sid.items()}
	itens_dat = None
	if dat:
		itens_dat = struct.unpack('<IH', open(dat, 'rb').read(6))[1]
	nomes, floorchange = {}, {}
	x = open('data/items/items.xml', encoding='latin-1').read()
	for m in re.finditer(r'<item (?:id="(\d+)"|fromid="(\d+)" toid="(\d+)")([^>]*?)(/>|>(.*?)</item>)', x, re.S):
		a, b = int(m.group(1) or m.group(2)), int(m.group(1) or m.group(3))
		nm = re.search(r'name="([^"]*)"', m.group(4))
		fc = re.search(r'key="floorchange" value="(\w+)"', m.group(6) or '')
		for i in range(a, b + 1):
			if nm:
				nomes.setdefault(i, nm.group(1))
			if fc:
				floorchange[i] = fc.group(1).lower()

	print('>> lendo o mapa (pode levar alguns minutos)...', flush=True)
	flags[Pisos.CHAO_OK] = (GRUPO_GROUND, 0)
	flags[Pisos.SOLIDO] = (0, F_BLOCKSOLID)

	def interessa(itens):
		for iid, at in itens:
			if at or iid not in flags or iid in floorchange or flags[iid][1] & F_FLOORDOWN:
				return True
			cid = sid_cid.get(iid)
			if itens_dat and cid and cid > itens_dat:
				return True
		return False

	tiles, cidades = ler_mapa(interessa, flags)
	print('   %d pisos, %d cidades' % (len(tiles), len(cidades)), flush=True)

	def andavel(pos):
		t = tiles.get(pos)
		if not t or not t[1]:
			return False
		g = flags.get(t[1][0][0])
		if not g or g[0] != GRUPO_GROUND:
			return False
		for iid, _ in t[1]:
			f = flags.get(iid)
			if f and f[1] & F_BLOCKSOLID:
				return False
		return True

	def tem_chao(pos):
		t = tiles.get(pos)
		return bool(t and t[1] and flags.get(t[1][0][0], (0, 0))[0] == GRUPO_GROUND)

	prob = defaultdict(list)
	uids = defaultdict(list)
	# direcoes de floorchange do piso inteiro (soma de todos os itens, como no servidor: src/tile.cpp queryDestination)
	def direcoes(itens):
		ds = set()
		for iid, _ in itens:
			fc = floorchange.get(iid)
			if fc and fc != 'down' and 'roof' not in nomes.get(iid, '').lower():
				ds.add(fc)
		return ds

	def desce(itens):
		return any((flags.get(iid, (0, 0))[1] & F_FLOORDOWN) or floorchange.get(iid) == 'down' for iid, _ in itens)

	def destino_descida(pos):
		x, y, z = pos[0], pos[1], pos[2] + 1
		s = tiles.get((x, y - 1, z))
		if s and 'southalt' in direcoes(s[1]):
			return (x, y - 2, z)
		e = tiles.get((x - 1, y, z))
		if e and 'eastalt' in direcoes(e[1]):
			return (x - 2, y, z)
		b = tiles.get((x, y, z))
		if not b:
			return None
		ds = direcoes(b[1])
		dx = (-1 if 'east' in ds else 0) + (-2 if 'eastalt' in ds else 0) + (1 if 'west' in ds else 0)
		dy = (1 if 'north' in ds else 0) + (-1 if 'south' in ds else 0) + (-2 if 'southalt' in ds else 0)
		return (x + dx, y + dy, z)

	for pos, (fl, itens, casa) in tiles.items():
		if not itens:
			continue
		for iid, at in itens:
			if iid not in flags:
				prob['item_desconhecido'].append((pos, iid))
				continue
			cid = sid_cid.get(iid)
			if itens_dat and cid and cid > itens_dat:
				prob['sem_desenho'].append((pos, iid))
			if 'uid' in at and at['uid'] > 0:
				uids[at['uid']].append(pos)
			if 'tele' in at:
				dx, dy, dz = at['tele']
				if (dx, dy, dz) == (0, 0, 0):
					prob['teleporte_sem_destino'].append((pos, iid))
				elif not tem_chao((dx, dy, dz)):
					prob['teleporte_destino_ruim'].append((pos, iid, (dx, dy, dz)))
		if desce(itens):
			d = destino_descida(pos)
			if d is None or not tem_chao(d):
				iid = next(i for i, _ in itens if (flags.get(i, (0, 0))[1] & F_FLOORDOWN) or floorchange.get(i) == 'down')
				prob['buraco_sem_saida'].append((pos, iid, d or (pos[0], pos[1], pos[2] + 1)))
		else:
			ds = direcoes(itens)
			if ds:
				dx = (1 if 'east' in ds else 0) + (-1 if 'west' in ds else 0) + (2 if 'eastalt' in ds else 0)
				dy = (-1 if 'north' in ds else 0) + (1 if 'south' in ds else 0) + (2 if 'southalt' in ds else 0)
				cima = (pos[0] + dx, pos[1] + dy, pos[2] - 1)
				if not tem_chao(cima):
					iid = next(i for i, _ in itens if floorchange.get(i) in ds)
					prob['escada_sem_saida'].append((pos, iid, cima))

	for uid, ps in uids.items():
		if len(ps) > 1:
			prob['unique_id_repetido'].append((ps[0], uid, ps[1:]))

	for tid, nome, temp in cidades:
		if not andavel(temp):
			prob['templo_ruim'].append((temp, nome))

	# spawns
	try:
		raiz = ET.parse('data/world/forgotten-spawn.xml').getroot()
		for sp in raiz:
			cx, cy, cz = int(sp.get('centerx')), int(sp.get('centery')), int(sp.get('centerz'))
			for c in sp:
				pos = (cx + int(c.get('x', 0)), cy + int(c.get('y', 0)), int(c.get('z', cz)))
				t = tiles.get(pos)
				tipo = 'spawn_npc' if c.tag == 'npc' else 'spawn_monstro'
				if not t or not andavel(pos):
					prob[tipo + '_bloqueado'].append((pos, c.get('name')))
				elif c.tag == 'monster' and t[0] & TILE_PZ:
					prob['spawn_monstro_em_pz'].append((pos, c.get('name')))
	except (OSError, ET.ParseError) as e:
		print('   spawns nao lidos:', e)

	# relatorio
	def cidade_perto(pos):
		melhor, dm = '?', 1e9
		for _, nome, (tx, ty, tz) in cidades:
			dist = math.hypot(tx - pos[0], ty - pos[1])
			if dist < dm:
				melhor, dm = nome, dist
		return melhor if dm < 400 else 'longe de cidades'

	TITULOS = [
		('teleporte_destino_ruim', 'Teleportes com destino sem piso'),
		('teleporte_sem_destino', 'Teleportes sem destino'),
		('escada_sem_saida', 'Escadas/rampas de subir sem saida em cima'),
		('buraco_sem_saida', 'Buracos/escadas de descer sem piso embaixo'),
		('templo_ruim', 'Templos de cidade sem piso andavel'),
		('spawn_monstro_bloqueado', 'Monstros nascendo fora do mapa ou em lugar bloqueado'),
		('spawn_monstro_em_pz', 'Monstros nascendo em protection zone'),
		('spawn_npc_bloqueado', 'NPCs fora do mapa ou em lugar bloqueado'),
		('unique_id_repetido', 'Unique ids repetidos'),
		('item_desconhecido', 'Itens que o servidor nao conhece'),
		('sem_desenho', 'Itens sem desenho no cliente'),
	]
	linhas = ['# Auditoria do mapa (tools/auditar_mapa.py)', '',
		'%d pisos, %d cidades.' % (len(tiles), len(cidades)), '', '| Problema | Quantidade |', '|---|---|']
	for k, t in TITULOS:
		linhas.append('| %s | %d |' % (t, len(prob[k])))
	for k, t in TITULOS:
		if not prob[k]:
			continue
		linhas += ['', '## %s (%d)' % (t, len(prob[k])), '']
		por = defaultdict(list)
		for item in prob[k]:
			por[cidade_perto(item[0])].append(item)
		for cid, lst in sorted(por.items(), key=lambda kv: -len(kv[1])):
			ex = []
			for it in lst[:8]:
				extra = ''
				if len(it) > 1 and isinstance(it[1], int):
					extra = ' %s (%d)' % (nomes.get(it[1], '?'), it[1])
				elif len(it) > 1:
					extra = ' %s' % (it[1],)
				if len(it) > 2:
					extra += ' -> %s' % (it[2],)
				ex.append('%d,%d,%d%s' % (it[0] + (extra,)) if False else '%s%s' % ('%d,%d,%d' % it[0], extra))
			linhas.append('- **%s** (%d): %s%s' % (cid, len(lst), '; '.join(ex), ' ...' if len(lst) > 8 else ''))
	open('docs/auditoria_mapa.md', 'w').write('\n'.join(linhas) + '\n')
	if saida_json:
		json.dump({k: [[list(i[0])] + [list(v) if isinstance(v, tuple) else v for v in i[1:]] for i in prob[k]] for k, _ in TITULOS},
			open(saida_json, 'w'))
	for k, t in TITULOS:
		print('   %-60s %d' % (t, len(prob[k])))
	print('Relatorio: docs/auditoria_mapa.md')


if __name__ == '__main__':
	main()
