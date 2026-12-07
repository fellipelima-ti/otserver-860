#!/usr/bin/env python3
"""
FolgaOt - conserta escadas e buracos que levam a um piso que nao existe no nosso mapa.

Uso (na pasta do servidor, com o servidor desligado):
  python3 tools/consertar_escadas.py <otservbr.otbm do Canary> <auditoria.json do tools/auditar_mapa.py> [mapa original antes do Canary]

Para cada escada/rampa sem saida em cima e buraco/alcapao sem piso embaixo (achados pelo auditar_mapa.py com --json):
  - se o mapa do Canary tem o piso de destino, traz a regiao ligada a ele no mesmo andar (ate 600 pisos, so pisos que o
    nosso mapa nao tem), com os ids traduzidos para o nosso servidor e sem os itens que o cliente nao desenha;
  - chao que o nosso cliente nao desenha vira "dirt floor" (351).
Nada do nosso mapa e apagado: os pisos novos sao acrescentados. Depois: xz -T0 -6 -k -f data/world/forgotten.otbm
"""
import json
import struct
import sys
from collections import deque

sys.path.insert(0, __file__.rsplit('/', 1)[0])
from estender_itens import ler_otb  # noqa: E402
from consultar_tiles import ler_tiles, carregar_flags, andavel  # noqa: E402
from otbm_escrita import Area, gerar_areas  # noqa: E402
from juntar_mapas import Leitor, escapar, START, T_MAPDATA  # noqa: E402

MAPA = 'data/world/forgotten.otbm'
CHAO_PADRAO = 351
RAIO = 14
MAX_PISOS = 600


def acrescentar(caminho, area):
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
	out += d[L.p:]
	open(caminho, 'wb').write(out)


def main():
	canary_mapa, auditoria = sys.argv[1], sys.argv[2]
	a = json.load(open(auditoria))
	destinos = {tuple(x[2]) for x in a['escada_sem_saida'] + a['buraco_sem_saida'] if 0 <= x[2][2] <= 15}
	_, _, c2s, _ = ler_otb('data/items/items.otb')
	flags = carregar_flags('data/items/items.otb')

	# regioes em volta de cada destino (no mesmo andar) dos dois mapas
	caixa = set()
	for x, y, z in destinos:
		for dx in range(-RAIO, RAIO + 1):
			for dy in range(-RAIO, RAIO + 1):
				caixa.add((x + dx, y + dy, z))
	print('lendo %d pisos do mapa do Canary e do nosso...' % len(caixa), flush=True)
	canary = ler_tiles(canary_mapa, caixa)
	nosso = ler_tiles(MAPA, caixa)
	# acima do terreo, nada em cima do terreo do nosso mapa original (seria piso "fantasma" flutuando sobre a cidade)
	original = set()
	terreo_nosso, terreo_canary = {}, {}
	if len(sys.argv) > 3:
		chao7 = {(x, y, 7) for x, y, z in caixa if z < 7}
		original = set(ler_tiles(sys.argv[3], chao7))
		terreo_nosso = ler_tiles(MAPA, chao7)
		terreo_canary = ler_tiles(canary_mapa, chao7)

	def fantasma(x, y):
		# acima do terreo: so e fantasma se embaixo ainda e o terreo do mapa original (diferente do terreo do Canary)
		if (x, y, 7) not in original:
			return False
		n, c = terreo_nosso.get((x, y, 7)), terreo_canary.get((x, y, 7))
		return not (n and c and n[0] == c2s.get(c[0]))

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
	feitos, sem = 0, 0
	for dest in sorted(destinos):
		if dest not in canary or dest in nosso:
			sem += 1
			continue
		fila, vistos = deque([dest]), {dest}
		pegos = 0
		while fila and pegos < MAX_PISOS:
			p = fila.popleft()
			if p in nosso or p not in canary or p in area.tiles:
				continue
			if p[2] < 7 and fantasma(p[0], p[1]):
				continue
			chao, itens = traduzir(canary[p])
			area.chao(*p, chao)
			for i in itens:
				area.item(*p, i)
			pegos += 1
			if not andavel([chao] + itens, flags):
				continue
			for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
				q = (p[0] + dx, p[1] + dy, p[2])
				if q not in vistos and abs(q[0] - dest[0]) <= RAIO and abs(q[1] - dest[1]) <= RAIO:
					vistos.add(q)
					fila.append(q)
		if pegos:
			feitos += 1
	print('destinos consertados: %d; sem piso no Canary (ou ja ok): %d; pisos novos: %d' % (feitos, sem, len(area.tiles)))
	if area.tiles:
		acrescentar(MAPA, area)
		print('mapa gravado')


if __name__ == '__main__':
	main()
