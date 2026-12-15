#!/usr/bin/env python3
"""
FolgaOt - tira "tetos flutuantes" (sombras que aparecem do nada) do mapa.

O tools/importar_mapa_todo.py trouxe do Canary cada piso que o nosso mapa nao tinha. Onde o Tibia atual construiu algo
(casa, torre, telhado) em cima de um terreno que no nosso mapa antigo continua sendo grama, areia ou pantano, veio so o
andar de cima da construcao: ele fica flutuando sobre o terreno antigo e o jogador ve uma "sombra" ou um teto sem casa.

Este script acha os pisos dos andares 0 a 6 que vieram do Canary (nao existem no mapa de antes da importacao) e estao em
cima de um piso do nosso mapa antigo cujo chao e diferente do chao do Canary naquela posicao. Tira esses pisos e o que
foi importado em cima deles (o lugar volta a ficar como no mapa antigo).

Uso (na pasta do servidor):
  python3 tools/remover_tetos_flutuantes.py <mapa de antes da importacao .otbm> <otservbr.otbm do Canary> [--aplicar]
Sem --aplicar so mostra quantos pisos e os lugares. Depois: xz -T0 -9 -k -f data/world/forgotten.otbm
"""
import struct
import sys
from collections import deque

sys.path.insert(0, __file__.rsplit('/', 1)[0])
from consultar_tiles import _props, _pular, _itens_do_no, ler_tiles, START  # noqa: E402
from tabela_traducao import ler_otb  # noqa: E402
from otbm_escrita import editar_mapa  # noqa: E402

MAPA = 'data/world/forgotten.otbm'


def listar(caminho, zs):
	d = open(caminho, 'rb').read()
	res = {}
	p = 4 + 2
	_, p = _props(d, p)
	p += 2
	_, p = _props(d, p)
	while d[p] == START:
		if d[p + 1] != 4:
			p = _pular(d, p)
			continue
		ini = p
		p += 2
		pr, p = _props(d, p)
		bx, by, bz = struct.unpack('<HHB', pr[:5])
		if bz not in zs:
			p = _pular(d, ini)
			continue
		while d[p] == START:
			ttipo = d[p + 1]
			p += 2
			pr, p = _props(d, p)
			x, y = bx + pr[0], by + pr[1]
			ids = []
			i = 2 + (4 if ttipo == 14 else 0)
			while i < len(pr):
				a = pr[i]
				i += 1
				if a == 3:
					i += 4
				elif a == 9:
					ids.append(struct.unpack('<H', pr[i:i + 2])[0])
					i += 2
				else:
					break
			while d[p] == START:
				if d[p + 1] == 6:
					p = _itens_do_no(d, p, ids)
				else:
					p = _pular(d, p)
			p += 1
			res[(x, y, bz)] = ids
		p += 1
	return res


def main():
	args = [a for a in sys.argv[1:] if not a.startswith('--')]
	if len(args) < 2:
		print(__doc__)
		sys.exit(1)
	antes, canary = args
	print('>> lendo os andares 0 a 6 do nosso mapa...', flush=True)
	cima = listar(MAPA, set(range(7)))
	antigo = ler_tiles(antes, set(cima))
	importados = {p: ids for p, ids in cima.items() if p not in antigo and ids}
	baixo = {(x, y, z + 1) for (x, y, z) in importados}
	nb = ler_tiles(MAPA, baixo)
	cb = ler_tiles(canary, baixo)
	ab = ler_tiles(antes, baixo)
	otb = ler_otb('data/items/items.otb')
	remover = set()
	for (x, y, z) in importados:
		b = (x, y, z + 1)
		if ab.get(b) and cb.get(b) and nb.get(b) and otb.get(nb[b][0], (0, 0))[1] != cb[b][0]:
			remover.add((x, y, z))
	mudou = True
	while mudou:
		mudou = False
		for (x, y, z) in importados:
			if (x, y, z) not in remover and (x, y, z + 1) in remover:
				remover.add((x, y, z))
				mudou = True
	# lugares (grupos de pisos vizinhos no mesmo andar)
	vistos, grupos = set(), []
	for p in remover:
		if p in vistos:
			continue
		fila, g = deque([p]), 0
		vistos.add(p)
		while fila:
			a = fila.popleft()
			g += 1
			for dx in (-1, 0, 1):
				for dy in (-1, 0, 1):
					n = (a[0] + dx, a[1] + dy, a[2])
					if n in remover and n not in vistos:
						vistos.add(n)
						fila.append(n)
		grupos.append((g, p))
	grupos.sort(reverse=True)
	print('%d pisos importados nos andares de cima; %d flutuando em %d lugares' % (len(importados), len(remover), len(grupos)))
	for g, p in grupos[:20]:
		print('   %5d pisos perto de %d, %d, %d' % (g, p[0], p[1], p[2]))
	if '--aplicar' in sys.argv and remover:
		editar_mapa(MAPA, remover_pisos=remover)
		print('>> %d pisos tirados de %s' % (len(remover), MAPA))


if __name__ == '__main__':
	main()
