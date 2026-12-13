#!/usr/bin/env python3
"""
FolgaOt - traz do mapa do Canary os pisos que faltam no nosso mapa dentro de caixas (nunca apaga nada nosso).

Uso (na pasta do servidor, com o servidor desligado):
  python3 tools/importar_regiao_canary.py <otservbr.otbm do Canary> [--chao ID] x0,y0,z0,x1,y1,z1 [x0,y0,z0,x1,y1,z1 ...]

--chao ID: piso cujo chao o nosso cliente nao desenha (salas do Tibia mais novo) entra com esse chao no lugar.

- So entram posicoes que nao tem piso no data/world/forgotten.otbm;
- ids do cliente (Canary) viram ids do nosso servidor; item que o nosso cliente nao desenha fica de fora;
- action id, texto, destino de teleport e quantidade vem junto (unique id so se nao for de quest:
  o QC poe os de quest ao ligar o servidor; os do mapa do Canary ficam de fora).
"""
import struct
import sys
from collections import defaultdict

sys.path.insert(0, __file__.rsplit('/', 1)[0])
from estender_itens import ler_otb  # noqa: E402
from juntar_mapas import Leitor, escapar, START, END, T_MAPDATA, T_TILEAREA, T_TILE, T_ITEM, T_HOUSETILE  # noqa: E402
from consultar_tiles import ler_tiles  # noqa: E402

MAPA = 'data/world/forgotten.otbm'
A_AID, A_UID, A_TEXT, A_DESC, A_TELE, A_ITEM, A_DEPOT, A_CHARGES_U8, A_HOUSEDOOR, A_COUNT, A_DUR, A_DECAY, A_CHARGES = 4, 5, 6, 7, 8, 9, 10, 12, 14, 15, 16, 17, 22


def ler_item(L, d, c2s, sem):
	L.p += 2
	pr = L.props_ate_filho()
	iid = struct.unpack('<H', pr[:2])[0]
	at, i = [], 2
	while i < len(pr):
		a = pr[i]
		i += 1
		if a in (A_AID, A_UID, A_DEPOT, A_CHARGES):
			if a != A_UID:  # unique id de quest o QC poe ao ligar (repetido daria aviso de duplicado)
				at.append((a, pr[i:i + 2]))
			i += 2
		elif a in (A_TEXT, A_DESC):
			n = struct.unpack('<H', pr[i:i + 2])[0]
			at.append((a, pr[i:i + 2 + n]))
			i += 2 + n
		elif a == A_TELE:
			at.append((a, pr[i:i + 5]))
			i += 5
		elif a in (A_COUNT, A_CHARGES_U8, A_HOUSEDOOR, A_DECAY):
			at.append((a, pr[i:i + 1]))
			i += 1
		elif a == A_DUR:
			at.append((a, pr[i:i + 4]))
			i += 4
		else:
			break  # atributo desconhecido: o resto fica de fora
	filhos = []
	while d[L.p] == START:
		filhos.append(ler_item(L, d, c2s, sem))
	L.p += 1
	s = c2s.get(iid)
	if s is None:
		sem.add(iid)
		return None
	return (s, at, [f for f in filhos if f])


def no_item(item):
	iid, at, filhos = item
	pr = struct.pack('<H', iid) + b''.join(bytes([a]) + v for a, v in at)
	return bytes([START, T_ITEM]) + escapar(pr) + b''.join(no_item(f) for f in filhos) + bytes([END])


def ler_regioes(caminho, caixas, c2s, chao=None):
	L = Leitor(caminho)
	d = L.d
	L.p += 2
	L.props_ate_filho()
	L.p += 2
	L.props_ate_filho()
	tiles, sem = {}, set()

	def dentro(x, y, z):
		return any(c[0] <= x <= c[3] and c[1] <= y <= c[4] and c[2] <= z <= c[5] for c in caixas)
	while d[L.p] == START:
		if d[L.p + 1] != T_TILEAREA:
			L.pular_no_cru()
			continue
		ini = L.p
		L.p += 2
		bx, by, bz = struct.unpack('<HHB', L.ler_props(5))
		if not any(c[2] <= bz <= c[5] and bx <= c[3] and bx + 255 >= c[0] and by <= c[4] and by + 255 >= c[1] for c in caixas):
			L.p = ini
			L.pular_no_cru()
			continue
		L.props_ate_filho()
		while d[L.p] == START:
			tipo = d[L.p + 1]
			if tipo not in (T_TILE, T_HOUSETILE):
				L.pular_no_cru()
				continue
			L.p += 2
			pr = L.props_ate_filho()
			x, y = bx + pr[0], by + pr[1]
			if not dentro(x, y, bz) or tipo == T_HOUSETILE:
				while d[L.p] == START:
					L.pular_no_cru()
				L.p += 1
				continue
			itens, i, flags = [], 2, 0
			while i < len(pr):
				a = pr[i]
				i += 1
				if a == A_ITEM:
					iid = struct.unpack('<H', pr[i:i + 2])[0]
					i += 2
					s = c2s.get(iid)
					if s is None:
						sem.add(iid)
						if chao and not itens:
							itens.append((chao, [], []))
					else:
						itens.append((s, [], []))
				elif a == 3:
					flags = struct.unpack('<I', pr[i:i + 4])[0]
					i += 4
				else:
					break
			primeiro = not itens
			while d[L.p] == START:
				it = ler_item(L, d, c2s, sem)
				if it:
					itens.append(it)
				elif primeiro and chao and not itens:
					itens.append((chao, [], []))  # o chao do Canary e o primeiro item do piso
				primeiro = False
			L.p += 1
			if itens:
				tiles[(x, y, bz)] = (flags, itens)
		L.p += 1
	return tiles, sem


def gravar(novos):
	por_bloco = defaultdict(dict)
	for (x, y, z), v in novos.items():
		por_bloco[(x & 0xFF00, y & 0xFF00, z)][(x & 0xFF, y & 0xFF)] = v
	L = Leitor(MAPA)
	d = L.d
	out = bytearray(d[:4])
	L.p += 2
	out += bytes([START, 0]) + escapar(L.props_ate_filho())
	L.p += 2
	out += bytes([START, T_MAPDATA]) + escapar(L.props_ate_filho())
	feitos = set()

	def nos(lista):
		b = b''
		for (x, y), (flags, itens) in lista.items():
			pr = bytes([x, y]) + ((bytes([3]) + struct.pack('<I', flags)) if flags else b'')
			b += bytes([START, T_TILE]) + escapar(pr) + b''.join(no_item(i) for i in itens) + bytes([END])
		return b
	while d[L.p] == START:
		if d[L.p + 1] != T_TILEAREA:
			out += L.pular_no_cru()
			continue
		ini = L.p
		L.p += 2
		base = struct.unpack('<HHB', L.ler_props(5))
		L.p = ini
		cru = L.pular_no_cru()
		if base in por_bloco:
			out += cru[:-1] + nos(por_bloco[base]) + cru[-1:]
			feitos.add(base)
		else:
			out += cru
	for base, lista in por_bloco.items():
		if base not in feitos:
			out += bytes([START, T_TILEAREA]) + escapar(struct.pack('<HHB', *base)) + nos(lista) + bytes([END])
	out += d[L.p:]
	open(MAPA, 'wb').write(out)


def main():
	args = sys.argv[1:]
	chao = None
	if '--chao' in args:
		k = args.index('--chao')
		chao = int(args[k + 1])
		del args[k:k + 2]
	canary = args[0]
	caixas = [tuple(int(v) for v in c.split(',')) for c in args[1:]]
	_, _, c2s, _ = ler_otb('data/items/items.otb')
	tiles, sem = ler_regioes(canary, caixas, c2s, chao)
	nossos = ler_tiles(MAPA, set(tiles))
	novos = {p: v for p, v in tiles.items() if p not in nossos}
	gravar(novos)
	print('pisos do Canary nas caixas: %d; ja tinhamos: %d; trazidos: %d' % (len(tiles), len(tiles) - len(novos), len(novos)))
	if sem:
		print('itens que o nosso cliente nao desenha (ficaram de fora): %d ids' % len(sem))


if __name__ == '__main__':
	main()
