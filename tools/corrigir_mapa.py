#!/usr/bin/env python3
"""
FolgaOt - corrige os bugs do mapa que tem conserto automatico (achados pelo tools/auditar_mapa.py).

Uso (na pasta do servidor):  python3 tools/corrigir_mapa.py
  - spawns (data/world/forgotten-spawn.xml): monstro em parede/agua/fora do mapa ou em protection zone vai para o
    piso livre mais perto (ate 3 sqm, mesmo andar, fora de PZ e de casa); sem lugar, sai do spawn. NPC bloqueado
    vai para o piso livre mais perto.
  - templos (towns do data/world/forgotten.otbm): templo sem piso andavel vai para o piso livre mais perto; cidade sem
    nenhum piso em volta do templo passa a usar o templo da cidade 1.
Depois: xz -T0 -6 -k -f data/world/forgotten.otbm
"""
import re
import struct
import sys

sys.path.insert(0, __file__.rsplit('/', 1)[0])
import auditar_mapa as A  # noqa: E402
from consultar_tiles import carregar_flags  # noqa: E402

SPAWN = 'data/world/forgotten-spawn.xml'


def main():
	flags = carregar_flags('data/items/items.otb')
	print('>> lendo o mapa...', flush=True)
	tiles, cidades = A.ler_mapa()

	def andavel(pos, monstro=False):
		t = tiles.get(pos)
		if not t or not t[1]:
			return False
		if flags.get(t[1][0][0], (0, 0))[0] != A.GRUPO_GROUND:
			return False
		if any(flags.get(i, (0, 0))[1] & A.F_BLOCKSOLID for i, _ in t[1]):
			return False
		if monstro and (t[0] & A.TILE_PZ or t[2]):
			return False
		return True

	# ---------------------------------------------------------------- spawns
	ocupado = set()
	linhas = open(SPAWN, encoding='latin-1').read().split('\n')
	centro = None
	for l in linhas:
		m = re.search(r'<spawn centerx="(\d+)" centery="(\d+)" centerz="(\d+)"', l)
		if m:
			centro = tuple(int(v) for v in m.groups())
		m = re.search(r'<(monster|npc) [^>]*\bx="(-?\d+)" y="(-?\d+)" z="(\d+)"', l)
		if m and centro:
			ocupado.add((centro[0] + int(m.group(2)), centro[1] + int(m.group(3)), int(m.group(4))))

	movidos, tirados, npcs = 0, 0, 0
	saida = []
	centro = None
	for l in linhas:
		m = re.search(r'<spawn centerx="(\d+)" centery="(\d+)" centerz="(\d+)"', l)
		if m:
			centro = tuple(int(v) for v in m.groups())
		m = re.search(r'<(monster|npc) [^>]*\bx="(-?\d+)" y="(-?\d+)" z="(\d+)"', l)
		if not (m and centro):
			saida.append(l)
			continue
		eh_monstro = m.group(1) == 'monster'
		pos = (centro[0] + int(m.group(2)), centro[1] + int(m.group(3)), int(m.group(4)))
		if andavel(pos, eh_monstro):
			saida.append(l)
			continue
		novo = None
		for r in range(1, 4):
			for dy in range(-r, r + 1):
				for dx in range(-r, r + 1):
					if max(abs(dx), abs(dy)) != r:
						continue
					p = (pos[0] + dx, pos[1] + dy, pos[2])
					if p not in ocupado and andavel(p, eh_monstro):
						novo = p
						break
				if novo:
					break
			if novo:
				break
		if not novo:
			if eh_monstro:
				tirados += 1
				continue  # sem lugar: sai do spawn
			saida.append(l)
			continue
		ocupado.discard(pos)
		ocupado.add(novo)
		l = re.sub(r'\bx="-?\d+" y="-?\d+"', 'x="%d" y="%d"' % (novo[0] - centro[0], novo[1] - centro[1]), l, count=1)
		saida.append(l)
		if eh_monstro:
			movidos += 1
		else:
			npcs += 1
	open(SPAWN, 'w', encoding='latin-1').write('\n'.join(saida))
	print('   spawns: %d monstros movidos, %d tirados (sem lugar), %d NPCs movidos' % (movidos, tirados, npcs))

	# ---------------------------------------------------------------- templos
	principal = next((c[2] for c in cidades if c[0] == 1), None)
	novos = {}
	for tid, nome, temp in cidades:
		if andavel(temp):
			continue
		perto = [p for p in tiles if p[2] == temp[2] and abs(p[0] - temp[0]) <= 8 and abs(p[1] - temp[1]) <= 8 and andavel(p) and not tiles[p][2]]
		if perto:
			novo = min(perto, key=lambda p: (p[0] - temp[0]) ** 2 + (p[1] - temp[1]) ** 2)
		else:
			novo = principal
		novos[tid] = novo
		print('   templo de %s: %s -> %s%s' % (nome, temp, novo, '' if perto else ' (cidade sem mapa: templo da cidade 1)'))
	if novos:
		trocar_templos(novos)


def trocar_templos(novos):
	"""Reescreve o no TOWNS do .otbm com os templos novos (os outros nos ficam iguais)."""
	d = open(A.MAPA, 'rb').read()
	p = 4 + 2
	_, p = A.props(d, p)
	p += 2
	_, p = A.props(d, p)
	while d[p] == A.START:
		if d[p + 1] != 12:
			p = A.pular(d, p)
			continue
		ini = p
		fim = A.pular(d, p)
		out = bytearray([A.START, 12])
		q = p + 2
		pr, q = A.props(d, q)
		out += esc(pr)
		while d[q] == A.START:
			tipo = d[q + 1]
			q += 2
			pr, q = A.props(d, q)
			tid = struct.unpack('<I', pr[:4])[0]
			ln = struct.unpack('<H', pr[4:6])[0]
			if tid in novos:
				pr = pr[:6 + ln] + struct.pack('<HHB', *novos[tid]) + pr[11 + ln:]
			out += bytes([A.START, tipo]) + esc(pr)
			while d[q] == A.START:
				f2 = A.pular(d, q)
				out += d[q:f2]
				q = f2
			out += bytes([A.END])
			q += 1
		out += bytes([A.END])
		open(A.MAPA, 'wb').write(d[:ini] + bytes(out) + d[fim:])
		print('   mapa gravado (towns)')
		return
	print('   no TOWNS nao achado')


def esc(b):
	out = bytearray()
	for x in b:
		if x in (A.ESC, A.START, A.END):
			out.append(A.ESC)
		out.append(x)
	return bytes(out)


if __name__ == '__main__':
	main()
