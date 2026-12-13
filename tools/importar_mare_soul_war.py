#!/usr/bin/env python3
"""
FolgaOt - traz a area "Ebb and Flow" (mare) da Soul War do Canary para o nosso mapa.

Uso (na pasta do servidor):
  python3 tools/importar_mare_soul_war.py <pasta do canary>

No Canary a area tem 3 mapas extras (world/quest/soul_war/ebb_and_flow): a base (ebb-flow.otbm), a mare baixa
(ebb-flow-empty.otbm) e a mare cheia (ebb-flow-inundate.otbm), trocados com Game.loadMap a cada 2 minutos.
Aqui:
  - a base com a mare baixa por cima vai fixa para o data/world/forgotten.otbm (os tiles nossos dessas posicoes saem);
  - os tiles que mudam na mare cheia vao para data/scripts/lib/quests_soulwar_mare.lua (as duas versoes de cada um);
    o Game.loadMap de data/scripts/lib/quests_soulwar.lua troca o conteudo deles com o jogo rodando.
Ids do cliente (Canary) viram ids do nosso servidor; item que o nosso cliente nao desenha fica de fora.
Os mapas do Canary tem lixo perto da origem (x ~1000): so a regiao da Soul War e usada.
"""
import struct
import sys
from collections import defaultdict

sys.path.insert(0, __file__.rsplit('/', 1)[0])
from estender_itens import ler_otb  # noqa: E402
from juntar_mapas import Leitor, escapar, START, END, T_MAPDATA, T_TILEAREA, T_TILE, T_ITEM, T_HOUSETILE  # noqa: E402

MAPA = 'data/world/forgotten.otbm'
LUA = 'data/scripts/lib/quests_soulwar_mare.lua'
X0, X1, Y0, Y1, ZS = 33860, 33980, 30975, 31165, (8, 9)
A_TELE, A_COUNT, A_ITEM = 8, 15, 9


def dentro(x, y, z):
	return X0 <= x <= X1 and Y0 <= y <= Y1 and z in ZS


def ler_mapa(caminho, c2s):
	"""{(x, y, z): [(id, {'tele': (x, y, z), 'n': count}), ...]} (o primeiro e o chao, se tiver)."""
	L = Leitor(caminho)
	d = L.d
	L.p += 2
	L.props_ate_filho()
	L.p += 2
	L.props_ate_filho()
	tiles, sem = {}, set()

	def conv(i):
		s = c2s.get(i)
		if s is None:
			sem.add(i)
		return s

	def item(L):
		L.p += 2
		pr = L.props_ate_filho()
		iid = struct.unpack('<H', pr[:2])[0]
		at, i = {}, 2
		while i < len(pr):
			a = pr[i]
			i += 1
			if a == A_TELE:
				at['tele'] = struct.unpack('<HHB', pr[i:i + 5])
				i += 5
			elif a == A_COUNT:
				at['n'] = pr[i]
				i += 1
			else:
				raise ValueError('atributo %d nao tratado (item %d)' % (a, iid))
		while d[L.p] == START:
			L.pular_no_cru()  # nenhum dos mapas tem item dentro de item
		L.p += 1
		return iid, at

	while d[L.p] == START:
		if d[L.p + 1] != T_TILEAREA:
			L.pular_no_cru()
			continue
		L.p += 2
		bx, by, bz = struct.unpack('<HHB', L.ler_props(5))
		L.props_ate_filho()
		while d[L.p] == START:
			assert d[L.p + 1] == T_TILE
			L.p += 2
			pr = L.props_ate_filho()
			x, y, z = bx + pr[0], by + pr[1], bz
			lista, i = [], 2
			while i < len(pr):
				a = pr[i]
				i += 1
				if a == A_ITEM:
					lista.append((struct.unpack('<H', pr[i:i + 2])[0], {}))
					i += 2
				elif a == 3:
					i += 4
				else:
					raise ValueError('atributo de tile %d em %d,%d,%d' % (a, x, y, z))
			while d[L.p] == START:
				lista.append(item(L))
			L.p += 1
			if dentro(x, y, z):
				conv_lista = []
				for iid, at in lista:
					s = conv(iid)
					if s is not None:
						conv_lista.append((s, at))
				tiles[(x, y, z)] = conv_lista
		L.p += 1
	return tiles, sem


def no_tile(x, y, lista):
	out = bytearray([START, T_TILE]) + escapar(bytes([x & 0xFF, y & 0xFF]))
	for iid, at in lista:
		pr = struct.pack('<H', iid)
		if 'n' in at:
			pr += bytes([A_COUNT, at['n']])
		if 'tele' in at:
			pr += bytes([A_TELE]) + struct.pack('<HHB', *at['tele'])
		out += bytes([START, T_ITEM]) + escapar(pr) + bytes([END])
	out += bytes([END])
	return bytes(out)


def gravar_mapa(fixo):
	"""Troca no nosso mapa os tiles das posicoes de 'fixo' pela versao do Canary (blocos novos se faltar)."""
	por_bloco = defaultdict(dict)
	for (x, y, z), lista in fixo.items():
		por_bloco[(x & 0xFF00, y & 0xFF00, z)][(x & 0xFF, y & 0xFF)] = lista
	L = Leitor(MAPA)
	d = L.d
	out = bytearray(d[:4])
	L.p += 2
	out += bytes([START, 0]) + escapar(L.props_ate_filho())
	L.p += 2
	out += bytes([START, T_MAPDATA]) + escapar(L.props_ate_filho())
	feitos, tirados, casas = set(), 0, 0
	while d[L.p] == START:
		if d[L.p + 1] != T_TILEAREA:
			out += L.pular_no_cru()
			continue
		ini = L.p
		L.p += 2
		base = struct.unpack('<HHB', L.ler_props(5))
		L.p = ini
		if base not in por_bloco:
			out += L.pular_no_cru()
			continue
		novos = por_bloco[base]
		L.p += 2
		out += bytes([START, T_TILEAREA]) + escapar(L.props_ate_filho())
		while d[L.p] == START:
			tipo = d[L.p + 1]
			ini = L.p
			L.p += 2
			xy = tuple(L.ler_props(2))
			L.p = ini
			cru = L.pular_no_cru()
			if xy in novos:
				if tipo == T_HOUSETILE:
					casas += 1  # casa nao sai (nao deve ter nenhuma aqui)
					out += cru
					continue
				tirados += 1
				continue
			out += cru
		for (x, y), lista in novos.items():
			out += no_tile(x, y, lista)
		feitos.add(base)
		assert d[L.p] == END
		out += bytes([END])
		L.p += 1
	for base, novos in por_bloco.items():
		if base in feitos:
			continue
		out += bytes([START, T_TILEAREA]) + escapar(struct.pack('<HHB', *base))
		for (x, y), lista in novos.items():
			out += no_tile(x, y, lista)
		out += bytes([END])
	out += d[L.p:]
	open(MAPA, 'wb').write(out)
	return tirados, casas


def lua_tile(lista):
	partes = []
	for iid, at in lista:
		s = str(iid)
		if 'n' in at and at['n'] > 1:
			s += 'x%d' % at['n']
		if 'tele' in at:
			s += '>%d,%d,%d' % at['tele']
		partes.append(s)
	return ' '.join(partes)


def main():
	canary = sys.argv[1]
	pasta = canary + '/data-otservbr-global/world/quest/soul_war/ebb_and_flow/'
	_, _, c2s, _ = ler_otb('data/items/items.otb')
	base, s1 = ler_mapa(pasta + 'ebb-flow.otbm', c2s)
	baixa, s2 = ler_mapa(pasta + 'ebb-flow-empty.otbm', c2s)
	cheia, s3 = ler_mapa(pasta + 'ebb-flow-inundate.otbm', c2s)
	sem = s1 | s2 | s3
	if sem:
		print('itens que o nosso cliente nao desenha (ficaram de fora): %s' % sorted(sem))
	fixo = dict(base)
	fixo.update(baixa)
	# a mare cheia so troca o conteudo de tiles que ja existem: os que so ela tem entram fixos
	for p, lista in cheia.items():
		if p not in fixo:
			fixo[p] = lista
	muda = sorted(p for p in cheia if cheia[p] != fixo[p])
	tirados, casas = gravar_mapa(fixo)
	print('mapa: %d tiles da mare gravados (%d nossos trocados, %d casas mantidas)' % (len(fixo), tirados, casas))
	with open(LUA, 'w') as f:
		f.write('-- FolgaOt: gerado por tools/importar_mare_soul_war.py (nao editar a mao)\n')
		f.write('-- tiles da area Ebb and Flow da Soul War que mudam com a mare: {x, y, z, mare cheia, mare baixa}\n')
		f.write('-- cada tile: "chao item item..."; "IDxN" = quantidade, "ID>x,y,z" = destino de teleport\n')
		f.write('SoulWarMare = {\n')
		for (x, y, z) in muda:
			f.write('{%d,%d,%d,"%s","%s"},\n' % (x, y, z, lua_tile(cheia[(x, y, z)]), lua_tile(fixo[(x, y, z)])))
		f.write('}\n')
	print('lua: %d tiles mudam com a mare -> %s' % (len(muda), LUA))


if __name__ == '__main__':
	main()
