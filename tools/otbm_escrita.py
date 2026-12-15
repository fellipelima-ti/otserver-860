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


# ---------------------------------------------------------------- edicao no lugar (cidades prontas)
T_TOWNS, T_TOWN, T_HOUSETILE = 12, 13, 14


def _props_tile(L):
	"""Le x, y relativos de um TILE/HOUSETILE a partir do START (sem mover L.p)."""
	ini = L.p
	L.p += 2
	pr = L.ler_props(2)
	L.p = ini
	return pr[0], pr[1]


def ler_regiao(caminho, x0, y0, x1, y1, zs):
	"""{(x, y, z): {'casa': bool, 'flags': int, 'itens': [ids], 'chao': id}} de uma regiao."""
	from consultar_tiles import ler_tiles
	pos = {(x, y, z) for x in range(x0, x1 + 1) for y in range(y0, y1 + 1) for z in zs}
	itens = ler_tiles(caminho, pos)
	casas = set()
	L = Leitor(caminho)
	d = L.d
	L.p += 2
	L.props_ate_filho()
	L.p += 2
	L.props_ate_filho()
	while d[L.p] == START:
		if d[L.p + 1] != T_TILEAREA:
			L.pular_no_cru()
			continue
		ini = L.p
		L.p += 2
		bx, by, bz = struct.unpack('<HHB', L.ler_props(5))
		if bz not in zs or bx + 255 < x0 or bx > x1 or by + 255 < y0 or by > y1:
			L.p = ini
			L.pular_no_cru()
			continue
		L.props_ate_filho()
		while d[L.p] == START:
			tipo = d[L.p + 1]
			if tipo == T_HOUSETILE:
				tx, ty = _props_tile(L)
				casas.add((bx + tx, by + ty, bz))
			L.pular_no_cru()
		L.p += 1
	out = {}
	for p, ids in itens.items():
		out[p] = {'casa': p in casas, 'chao': ids[0] if ids else None, 'itens': ids[1:]}
	return out


def editar_mapa(caminho, adicionar=None, remover_blocos=(), remover_towns=(), remover_pisos=()):
	"""Acrescenta itens em pisos que ja existem (adicionar = {(x, y, z): [(iid, at), ...]}),
	apaga blocos inteiros, pisos soltos (remover_pisos = {(x, y, z)}) e cidades (pelo id).
	Devolve quantos pisos receberam itens."""
	adicionar = adicionar or {}
	remover_blocos = set(remover_blocos)
	por_bloco = defaultdict(dict)
	for (x, y, z), lista in adicionar.items():
		por_bloco[(x & 0xFF00, y & 0xFF00, z)][(x & 0xFF, y & 0xFF)] = lista
	tirar = defaultdict(set)
	for (x, y, z) in remover_pisos:
		tirar[(x & 0xFF00, y & 0xFF00, z)].add((x & 0xFF, y & 0xFF))
	L = Leitor(caminho)
	d = L.d
	out = bytearray(d[:4])
	L.p += 2
	out += bytes([START, 0]) + escapar(L.props_ate_filho())
	L.p += 2
	out += bytes([START, T_MAPDATA]) + escapar(L.props_ate_filho())
	feitos = 0
	while d[L.p] == START:
		tipo = d[L.p + 1]
		if tipo == T_TILEAREA:
			ini = L.p
			L.p += 2
			base = struct.unpack('<HHB', L.ler_props(5))
			L.p = ini
			if base in remover_blocos:
				L.pular_no_cru()
				continue
			if base not in por_bloco and base not in tirar:
				out += L.pular_no_cru()
				continue
			alvos = por_bloco.get(base, {})
			sair = tirar.get(base, set())
			L.p += 2
			out += bytes([START, T_TILEAREA]) + escapar(L.props_ate_filho())
			while d[L.p] == START:
				txy = _props_tile(L)
				cru = L.pular_no_cru()
				if txy in sair:
					continue
				if txy in alvos:
					extra = b''.join(no_item(iid, at) for iid, at in alvos[txy])
					cru = cru[:-1] + extra + cru[-1:]
					feitos += 1
				out += cru
			assert d[L.p] == END
			out += bytes([END])
			L.p += 1
		elif tipo == T_TOWNS and remover_towns:
			L.p += 2
			L.props_ate_filho()
			out += bytes([START, T_TOWNS])
			while d[L.p] == START:
				ini = L.p
				L.p += 2
				tid = struct.unpack('<I', L.ler_props(4))[0]
				L.p = ini
				cru = L.pular_no_cru()
				if tid not in remover_towns:
					out += cru
			out += bytes([END])
			L.p += 1
		else:
			out += L.pular_no_cru()
	out += d[L.p:]
	open(caminho, 'wb').write(out)
	return feitos


def editar_itens(caminho, regras):
	"""Troca ou tira itens de pisos que ja existem, sem mexer no resto do piso (marcacoes, casa, outros itens).
	regras = {(x, y, z): {'tirar': {ids}, 'trocar': {id_velho: id_novo}}}. Devolve quantos pisos mudaram."""
	por_bloco = defaultdict(dict)
	for (x, y, z), r in regras.items():
		por_bloco[(x & 0xFF00, y & 0xFF00, z)][(x & 0xFF, y & 0xFF)] = r
	L = Leitor(caminho)
	d = L.d
	out = bytearray(d[:4])
	L.p += 2
	out += bytes([START, 0]) + escapar(L.props_ate_filho())
	L.p += 2
	out += bytes([START, T_MAPDATA]) + escapar(L.props_ate_filho())
	feitos = 0

	def ler_u16_cru(p):
		"""le um u16 com escapes a partir de p; devolve (valor, p depois)."""
		vals = []
		while len(vals) < 2:
			b = d[p]
			if b == 0xFD:
				vals.append(d[p + 1])
				p += 2
			else:
				vals.append(b)
				p += 1
		return vals[0] | (vals[1] << 8), p

	while d[L.p] == START:
		tipo = d[L.p + 1]
		if tipo != T_TILEAREA:
			out += L.pular_no_cru()
			continue
		ini = L.p
		L.p += 2
		base = struct.unpack('<HHB', L.ler_props(5))
		L.p = ini
		if base not in por_bloco:
			out += L.pular_no_cru()
			continue
		alvos = por_bloco[base]
		L.p += 2
		out += bytes([START, T_TILEAREA]) + escapar(L.props_ate_filho())
		while d[L.p] == START:
			txy = _props_tile(L)
			if txy not in alvos:
				out += L.pular_no_cru()
				continue
			r = alvos[txy]
			tirar, trocar = r.get('tirar', set()), r.get('trocar', {})
			ttipo = d[L.p + 1]
			L.p += 2
			pr = L.props_ate_filho()
			novo = bytearray(pr[:2])
			i = 2
			if ttipo == T_HOUSETILE:
				novo += pr[2:6]
				i = 6
			while i < len(pr):
				a = pr[i]
				if a == A_FLAGS:
					novo += pr[i:i + 5]
					i += 5
				elif a == A_ITEM:
					iid = struct.unpack('<H', pr[i + 1:i + 3])[0]
					i += 3
					if iid in tirar:
						continue
					novo += bytes([A_ITEM]) + u16(trocar.get(iid, iid))
				else:
					novo += pr[i:]
					break
			corpo = bytearray([START, ttipo]) + escapar(bytes(novo))
			while d[L.p] == START:
				cru = L.pular_no_cru()
				if cru[1] == T_ITEM:
					b = bytearray()
					q = 2
					while len(b) < 2:
						if cru[q] == 0xFD:
							b.append(cru[q + 1])
							q += 2
						else:
							b.append(cru[q])
							q += 1
					iid = b[0] | (b[1] << 8)
					if iid in tirar:
						continue
					if iid in trocar:
						cru = bytes([START, T_ITEM]) + escapar(u16(trocar[iid])) + cru[q:]
				corpo += cru
			assert d[L.p] == END
			L.p += 1
			corpo += bytes([END])
			out += corpo
			feitos += 1
		assert d[L.p] == END
		out += bytes([END])
		L.p += 1
	out += d[L.p:]
	open(caminho, 'wb').write(out)
	return feitos
