#!/usr/bin/env python3
"""
FolgaOt - grava areas novas num mapa .otbm (usado por tools/criar_hunts.py).

  from otbm_escrita import Area, gravar_mapa
  a = Area()
  a.chao(x, y, z, 9026)                       # piso
  a.item(x, y, z, 1387, tele=(x2, y2, z2))    # item (aid=, tele=, desc=)
  gravar_mapa('data/world/forgotten.otbm', a, remover={(base_x, base_y, z), ...})

As areas sao agrupadas em blocos de 256x256 (como o mapa guarda). Os blocos em `remover`
sao apagados do mapa antes (para gerar de novo sem duplicar).
"""
import struct
import sys
from collections import defaultdict

sys.path.insert(0, __file__.rsplit('/', 1)[0])
from juntar_mapas import Leitor, escapar, START, END, T_MAPDATA, T_TILEAREA, T_TILE, T_ITEM  # noqa: E402

A_FLAGS, A_AID, A_DESC, A_TELE, A_ITEM = 3, 4, 7, 8, 9
PZ = 1


def u16(v):
	return struct.pack('<H', v)


def u32(v):
	return struct.pack('<I', v)


class Area:
	def __init__(self):
		self.tiles = {}

	def tile(self, x, y, z):
		return self.tiles.setdefault((x, y, z), {'chao': None, 'itens': [], 'flags': 0})

	def chao(self, x, y, z, cid, flags=0):
		t = self.tile(x, y, z)
		t['chao'] = cid
		t['flags'] |= flags

	def item(self, x, y, z, iid, **at):
		self.tile(x, y, z)['itens'].append((iid, at))

	def blocos(self):
		return {(x & 0xFF00, y & 0xFF00, z) for (x, y, z) in self.tiles}


def no_item(iid, at):
	pr = u16(iid)
	if 'aid' in at:
		pr += bytes([A_AID]) + u16(at['aid'])
	if 'tele' in at:
		x, y, z = at['tele']
		pr += bytes([A_TELE]) + u16(x) + u16(y) + bytes([z])
	if 'desc' in at:
		txt = at['desc'].encode('latin-1')
		pr += bytes([A_DESC]) + u16(len(txt)) + txt
	return bytes([START, T_ITEM]) + escapar(pr) + bytes([END])


def gerar_areas(area):
	grupos = defaultdict(list)
	for (x, y, z), t in area.tiles.items():
		if t['chao'] is None and not t['itens']:
			continue
		grupos[(x & 0xFF00, y & 0xFF00, z)].append(((x, y), t))
	out = bytearray()
	for (bx, by, z), lista in sorted(grupos.items()):
		out += bytes([START, T_TILEAREA]) + escapar(u16(bx) + u16(by) + bytes([z]))
		for (x, y), t in sorted(lista):
			pr = bytes([x - bx, y - by])
			if t['flags']:
				pr += bytes([A_FLAGS]) + u32(t['flags'])
			if t['chao'] is not None:
				pr += bytes([A_ITEM]) + u16(t['chao'])
			out += bytes([START, T_TILE]) + escapar(pr)
			for iid, at in t['itens']:
				out += no_item(iid, at)
			out += bytes([END])
		out += bytes([END])
	return bytes(out)


def gravar_mapa(caminho, area, remover=()):
	remover = set(remover) | area.blocos()
	novo = gerar_areas(area)
	L = Leitor(caminho)
	d = L.d
	out = bytearray(d[:4])
	L.p += 2
	out += bytes([START, 0]) + escapar(L.props_ate_filho())
	assert d[L.p] == START and d[L.p + 1] == T_MAPDATA
	L.p += 2
	out += bytes([START, T_MAPDATA]) + escapar(L.props_ate_filho())
	out += novo
	tirados = 0
	while d[L.p] == START:
		if d[L.p + 1] == T_TILEAREA:
			ini = L.p
			L.p += 2
			base = struct.unpack('<HHB', L.ler_props(5))
			L.p = ini
			cru = L.pular_no_cru()
			if base in remover:
				tirados += 1
				continue
			out += cru
		else:
			out += L.pular_no_cru()
	out += d[L.p:]
	open(caminho, 'wb').write(out)
	return tirados
