#!/usr/bin/env python3
"""
FolgaOt - preenche com agua os buracos do mar (terreo sem piso nenhum, que o cliente mostra como azul liso).

Uso (na pasta do servidor, com o servidor desligado):
  python3 tools/preencher_mar.py x0 y0 x1 y1 [andar=7] [margem=8]

Dentro da caixa (mais a margem), so os pisos vazios ligados a borda da caixa por outros pisos vazios (o mar aberto)
viram agua; vazios cercados de terra ficam como estao. Nada do mapa e apagado: os pisos novos sao acrescentados.
Depois: xz -T0 -6 -k -f data/world/forgotten.otbm
"""
import random
import sys
from collections import deque

sys.path.insert(0, __file__.rsplit('/', 1)[0])
from consultar_tiles import ler_tiles  # noqa: E402
from otbm_escrita import Area  # noqa: E402
from consertar_escadas import acrescentar  # noqa: E402

MAPA = 'data/world/forgotten.otbm'
AGUA = list(range(4608, 4626))


def main():
	x0, y0, x1, y1 = (int(v) for v in sys.argv[1:5])
	z = int(sys.argv[5]) if len(sys.argv) > 5 else 7
	m = int(sys.argv[6]) if len(sys.argv) > 6 else 8
	x0, y0, x1, y1 = max(0, x0 - m), max(0, y0 - m), x1 + m, y1 + m
	existe = set(ler_tiles(MAPA, {(x, y, z) for x in range(x0, x1 + 1) for y in range(y0, y1 + 1)}))
	fila, mar = deque(), set()
	for x in range(x0, x1 + 1):
		for y in (y0, y1):
			fila.append((x, y))
	for y in range(y0, y1 + 1):
		for x in (x0, x1):
			fila.append((x, y))
	while fila:
		x, y = fila.popleft()
		if (x, y) in mar or (x, y, z) in existe or not (x0 <= x <= x1 and y0 <= y <= y1):
			continue
		mar.add((x, y))
		fila.extend(((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)))
	random.seed(860)
	area = Area()
	for x, y in mar:
		area.chao(x, y, z, random.choice(AGUA))
	print('pisos de agua novos: %d' % len(area.tiles))
	if area.tiles:
		acrescentar(MAPA, area)
		print('mapa gravado')


if __name__ == '__main__':
	main()
