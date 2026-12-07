#!/usr/bin/env python3
"""
FolgaOt - gera as hunts dos portais da Folgaria (casa do Jai da Boavista) e grava no mapa.

Uso (na pasta do servidor):  python3 tools/criar_hunts.py
  - cada hunt e uma caverna natural com varios andares, ligados por buraco (desce) e escada (sobe);
  - perto da chegada fica o portal de volta para a casa do Jai;
  - spawns em data/world/forgotten-spawn.xml (entre os marcadores HUNT n);
  - a chegada de cada hunt e gravada em data/lib/core/helblazer_cavernas.lua.
Depois, para guardar no repositorio: xz -T0 -6 -k -f data/world/forgotten.otbm
"""
import random
import re
import sys
from collections import deque

sys.path.insert(0, __file__.rsplit('/', 1)[0])
from otbm_escrita import Area, gravar_mapa  # noqa: E402

MAPA = 'data/world/forgotten.otbm'
SPAWN = 'data/world/forgotten-spawn.xml'
CAVERNAS = 'data/lib/core/helblazer_cavernas.lua'
VOLTA = (159, 387, 6)   # templo de Rhyves (se a hunt nao tiver 'volta')

# pecas de caverna (como as cavernas do mapa global)
ROCHA, AGUA = 9026, 4608
CHAOS, CHAO_PAREDE = [9021, 9022, 9023, 9024, 9025], 9021   # dirt floor (o 'earth' 9026 bloqueia: e o preenchimento de rocha)
BURACO, ESCADA, PORTAL, BRASEIRO = 383, 1386, 1387, 1484
DECORACAO = [3611, 3613, 6476, 3132, 3133]
# parede conforme o lado em que fica o chao livre (N, L, S, O) e os cantos
PAREDE = {
	'N': 5632, 'S': 5638, 'L': 5637, 'O': 5631, 'NS': 5638, 'LO': 5637,
	'NO': 5647, 'NL': 5651, 'LS': 5649, 'SO': 5650,
	'NLS': 5640, 'NSO': 5646, 'NLO': 5648, 'LSO': 5641, 'NLSO': 5643,
}
PAREDE_DIAG = {'nl': 5636, 'sl': 5633, 'no': 5635, 'so': 5634}
# rocha cinza de montanha (como nas montanhas do mapa global): lado aberto -> peca; o miolo e 'mountain' 919
MONTANHA = {'O': 4468, 'N': 4469, 'L': 4472, 'S': 4471, 'NO': 4470, 'NL': 4473, 'SO': 4474, 'LS': 4475,
			'NS': 4469, 'LO': 4468, 'NLS': 4473, 'NSO': 4470, 'NLO': 4470, 'LSO': 4475, 'NLSO': 4470}
MONTANHA_DIAG = {'no': 4479, 'nl': 4477, 'sl': 4476, 'so': 4478}
MONTANHA_MIOLO = 919
# bordas de margem (na terra, ao lado da agua/pantano): lado onde esta a agua -> peca
BORDAS = {
	4608: {'N': 4644, 'L': 4645, 'S': 4646, 'O': 4647, 'NO': 4648, 'NL': 4649, 'SO': 4650, 'LS': 4651,
		   'no': 4652, 'nl': 4653, 'so': 4654, 'sl': 4655},
	4691: {'N': 4713, 'L': 4714, 'S': 4715, 'O': 4716, 'NO': 4721, 'NL': 4722, 'SO': 4723, 'LS': 4724,
		   'no': 4717, 'nl': 4718, 'so': 4719, 'sl': 4720},
}
LADOS = (('N', 0, -1), ('L', 1, 0), ('S', 0, 1), ('O', -1, 0))
DIAGS = (('no', -1, -1), ('nl', 1, -1), ('so', -1, 1), ('sl', 1, 1))

HUNTS = [
	{
		'n': 1, 'volta': (114, 476, 11), 'nome': 'Cave das Almas', 'level': 300,
		'estilo': 'terra', 'praca': 407,
		'tema': {'parede': [1906, 1907, 1906, 391], 'pequeno': [3112, 3132, 3133, 1406, 1409, 7347, 3611],
				 'grande': [1407, 1408, 386, 387, 390], 'luz': [1484]},
		'x0': 1300, 'y0': 1100, 'w': 110, 'h': 110, 'andares': [8, 9, 10, 11], 'semente': 301,
		# por andar: lista de (monstro, peso)
		'monstros': {
			8: [('Flimsy Lost Soul', 6), ('Mean Lost Soul', 3), ('Freakish Lost Soul', 1)],
			9: [('Flimsy Lost Soul', 4), ('Mean Lost Soul', 4), ('Freakish Lost Soul', 2)],
			10: [('Flimsy Lost Soul', 2), ('Mean Lost Soul', 4), ('Freakish Lost Soul', 4)],
			11: [('Flimsy Lost Soul', 1), ('Mean Lost Soul', 3), ('Freakish Lost Soul', 6)],
		},
	},
	{
		'n': 2, 'volta': (171, 481, 5), 'nome': 'Cave das Medusas', 'level': 200,
		'estilo': 'rocha', 'praca': 424,
		'tema': {'parede': [891, 893, 4456, 4460], 'pequeno': [3611, 3613, 6476, 3112],
				 'grande': [1442, 1476, 1477, 1478, 1442, 3745, 3747, 1335], 'luz': [1484]},
		'x0': 1556, 'y0': 1100, 'w': 110, 'h': 110, 'andares': [8, 9, 10, 11], 'semente': 202,
		# lagos e aventureiros petrificados (estatuas)
		'chaos': [413, 413, 413, 10492], 'decoracao': [1442, 1443, 1476, 1477, 1478, 3611, 3613, 6476], 'lagos': 14,
		'monstros': {z: [('Medusa', 1)] for z in (8, 9, 10, 11)},
	},
	{
		'n': 3, 'volta': (303, 449, 7), 'nome': 'Boquinhas da Felicidade', 'level': 350,
		'estilo': 'rocha', 'praca': 424, 'manchas': [4570],
		'tema': {'parede': [891, 893, 4456, 4460], 'pequeno': [3112, 3132, 3133, 3611, 3613, 6476],
				 'grande': [1335, 2697, 7020], 'luz': [1484]},
		'x0': 1812, 'y0': 1100, 'w': 140, 'h': 140, 'andares': [8, 9, 10, 11], 'semente': 350,
		# Roshamuul: pedra cinza, ossadas; cave maior e mais cheia (mais de 250 por andar)
		'chaos': [4405, 4406, 4405, 4406, 4570], 'decoracao': [3132, 3133, 3611, 3613, 6476, 6476],
		'espaco': 12, 'grupo': (2, 3, 3),
		'monstros': {
			8: [('Frazzlemaw', 5), ('Silencer', 3), ('Guzzlemaw', 2)],
			9: [('Frazzlemaw', 3), ('Silencer', 3), ('Guzzlemaw', 4)],
			10: [('Frazzlemaw', 2), ('Silencer', 3), ('Guzzlemaw', 5)],
			11: [('Frazzlemaw', 1), ('Silencer', 3), ('Guzzlemaw', 6)],
		},
	},
	{
		'n': 4, 'volta': (278, 416, 7), 'nome': 'Vem pra Melhor', 'level': 400,
		'estilo': 'terra', 'praca': 413,
		'tema': {'parede': [4223, 4225, 1906], 'pequeno': [4178, 4182, 4223, 4225, 3132, 3133, 3112],
				 'grande': [2709, 2717, 10872, 2713], 'luz': [4172, 4172, 1484]},
		'x0': 2068, 'y0': 1100, 'w': 140, 'h': 140, 'andares': [8, 9, 10, 11], 'semente': 400,
		# Nightmare Isles: lama, pocas de pantano, ossadas; cave grande e cheia
		'chaos': [3264, 3265], 'decoracao': [3132, 3133, 3611, 3613, 6476],
		'agua': 4691, 'lagos': 30,
		'espaco': 11, 'grupo': (2, 3, 3),
		'monstros': {
			8: [('Retching Horror', 6), ('Choking Fear', 4)],
			9: [('Retching Horror', 5), ('Choking Fear', 5)],
			10: [('Retching Horror', 4), ('Choking Fear', 6)],
			11: [('Retching Horror', 3), ('Choking Fear', 7)],
		},
	},
	{
		'n': 5, 'volta': (214, 387, 9), 'nome': 'Sou de Isave', 'level': 450,
		'estilo': 'terra', 'praca': 412, 'manchas': [231],
		'tema': {'parede': [891, 893, 4456], 'pequeno': [3112, 3132, 3133, 891, 4460],
				 'grande': [2723, 2729, 2733, 2725, 5096, 1560, 3745, 3747, 1442], 'luz': [1484, 5061]},
		'x0': 2324, 'y0': 1100, 'w': 170, 'h': 170, 'andares': [8, 9, 10, 11], 'semente': 450,
		# Kilmaresh: areia, estatuas e ossadas; a maior cave ate agora
		'chaos': [231], 'decoracao': [1442, 1476, 1477, 3132, 3133, 3611, 3613],
		'espaco': 10, 'grupo': (2, 3, 3),
		'monstros': {
			8: [('Manticore', 4), ('Sphinx', 4), ('Feral Sphinx', 2)],
			9: [('Manticore', 3), ('Sphinx', 4), ('Feral Sphinx', 2), ('Lamassu', 1)],
			10: [('Manticore', 2), ('Sphinx', 3), ('Feral Sphinx', 3), ('Lamassu', 2)],
			11: [('Manticore', 1), ('Sphinx', 2), ('Feral Sphinx', 4), ('Lamassu', 3)],
		},
	},
	{
		'n': 6, 'volta': (306, 338, 7), 'nome': 'Vem ser Feliz', 'level': 200,
		'estilo': 'rocha', 'praca': 424, 'manchas': [9043],
		'tema': {'parede': [2740, 2742, 891, 4456], 'pequeno': [2740, 2742, 891, 4460],
				 'grande': [2784, 3986, 3990, 2700, 2703, 2706, 1335], 'luz': [1484]},
		'x0': 2510, 'y0': 1100, 'w': 190, 'h': 190, 'andares': [8, 9, 10, 11], 'semente': 600,
		# Carnivora's Rocks: grama entre as pedras, flores e pedras; muito grande e muito cheia
		'chaos': [4526, 9043], 'decoracao': [2740, 2742, 3611, 3613, 6476],
		'espaco': 10, 'grupo': (3, 3, 4),
		'monstros': {
			8: [('Lumbering Carnivor', 6), ('Spiky Carnivor', 3), ('Menacing Carnivor', 1)],
			9: [('Lumbering Carnivor', 4), ('Spiky Carnivor', 4), ('Menacing Carnivor', 2)],
			10: [('Lumbering Carnivor', 3), ('Spiky Carnivor', 4), ('Menacing Carnivor', 3)],
			11: [('Lumbering Carnivor', 2), ('Spiky Carnivor', 3), ('Menacing Carnivor', 5)],
		},
	},
	# ---- hunts de level alto do Tibia atual (portais nas pracas de Rhyves) ----
	{
		'n': 7, 'volta': (178, 375, 7), 'nome': 'Ninho das Cobras', 'level': 500,
		'estilo': 'terra', 'praca': 412, 'manchas': [231],
		'tema': {'parede': [2740, 2742, 891, 4456], 'pequeno': [2740, 2742, 3132, 3133, 3611],
				 'grande': [2723, 2729, 2733, 1442, 3745, 3747], 'luz': [1484, 5061]},
		'x0': 1300, 'y0': 1400, 'w': 160, 'h': 160, 'andares': [8, 9, 10, 11], 'semente': 700,
		# Cobra Bastion: grama, areia e estatuas de cobra
		'chaos': [4526, 4526, 9043], 'decoracao': [2740, 2742, 3611, 3613, 6476],
		'espaco': 12, 'grupo': (2, 3, 3),
		'monstros': {
			8: [('Cobra Scout', 5), ('Cobra Assassin', 4), ('Cobra Vizier', 1)],
			9: [('Cobra Scout', 4), ('Cobra Assassin', 4), ('Cobra Vizier', 2)],
			10: [('Cobra Scout', 3), ('Cobra Assassin', 4), ('Cobra Vizier', 3)],
			11: [('Cobra Scout', 2), ('Cobra Assassin', 4), ('Cobra Vizier', 4)],
		},
	},
	{
		'n': 8, 'volta': (182, 381, 7), 'nome': 'Fortaleza dos Falcoes', 'level': 550,
		'estilo': 'rocha', 'praca': 424, 'manchas': [4570],
		'tema': {'parede': [891, 893, 4456, 4460], 'pequeno': [3112, 3132, 3133, 3611, 3613],
				 'grande': [1442, 1476, 1477, 1478, 1335], 'luz': [1484]},
		'x0': 1520, 'y0': 1400, 'w': 160, 'h': 160, 'andares': [8, 9, 10, 11], 'semente': 750,
		# Falcon Bastion: pedra cinza e estatuas dos cavaleiros
		'chaos': [4405, 4406, 4405, 4406], 'decoracao': [1442, 1476, 3132, 3133, 3611],
		'espaco': 12, 'grupo': (2, 3, 3),
		'monstros': {
			8: [('Falcon Knight', 6), ('Falcon Paladin', 4)],
			9: [('Falcon Knight', 5), ('Falcon Paladin', 5)],
			10: [('Falcon Knight', 4), ('Falcon Paladin', 6)],
			11: [('Falcon Knight', 4), ('Falcon Paladin', 6)],
		},
	},
	{
		'n': 9, 'volta': (194, 391, 7), 'nome': 'Templo das Asuras', 'level': 600,
		'estilo': 'terra', 'praca': 407,
		'tema': {'parede': [1906, 1907, 391], 'pequeno': [3112, 3132, 3133, 1406, 1409, 3611],
				 'grande': [1407, 1408, 386, 387, 390], 'luz': [1484]},
		'x0': 1740, 'y0': 1400, 'w': 160, 'h': 160, 'andares': [8, 9, 10, 11], 'semente': 800,
		# templo das Asuras: piso escuro e marmore
		'chaos': [413, 413, 413, 10492], 'decoracao': [1442, 1443, 3611, 3613, 6476],
		'espaco': 11, 'grupo': (2, 3, 3),
		'monstros': {
			8: [('True Midnight Asura', 5), ('True Dawnfire Asura', 5)],
			9: [('True Midnight Asura', 5), ('True Dawnfire Asura', 5)],
			10: [('True Midnight Asura', 5), ('True Dawnfire Asura', 5)],
			11: [('True Midnight Asura', 5), ('True Dawnfire Asura', 5)],
		},
	},
	{
		'n': 10, 'volta': (170, 364, 7), 'nome': 'Forja do Ferumbras', 'level': 800,
		'estilo': 'rocha', 'praca': 424, 'manchas': [4570],
		'tema': {'parede': [891, 893, 4456, 4460], 'pequeno': [3112, 3132, 3133, 3611, 3613, 6476],
				 'grande': [1335, 2697, 7020], 'luz': [1484, 1484]},
		'x0': 1960, 'y0': 1400, 'w': 170, 'h': 170, 'andares': [8, 9, 10, 11], 'semente': 850,
		# Ferumbras Ascension: rocha escura e ossadas (lava do 8.60 apaga itens: nao usar); monstros fortes, grupos menores
		'chaos': [4405, 4406, 4570], 'decoracao': [3132, 3133, 3611, 3613, 6476],
		'espaco': 14, 'grupo': (1, 2, 2),
		'monstros': {
			8: [('Brachiodemon', 5), ('Infernal Phantom', 4), ('Infernal Demon', 1)],
			9: [('Brachiodemon', 4), ('Infernal Phantom', 4), ('Infernal Demon', 2)],
			10: [('Brachiodemon', 3), ('Infernal Phantom', 4), ('Infernal Demon', 3)],
			11: [('Brachiodemon', 2), ('Infernal Phantom', 4), ('Infernal Demon', 4)],
		},
	},
	{
		'n': 11, 'volta': (167, 413, 7), 'nome': 'Guerra das Almas', 'level': 1000,
		'estilo': 'terra', 'praca': 413,
		'tema': {'parede': [4223, 4225, 1906], 'pequeno': [4178, 4182, 4223, 4225, 3132, 3133, 3112],
				 'grande': [2709, 2717, 10872, 2713], 'luz': [4172, 4172, 1484]},
		'x0': 2200, 'y0': 1400, 'w': 180, 'h': 180, 'andares': [8, 9, 10, 11], 'semente': 900,
		# Soul War: lama, pocas de pantano e ossadas; os monstros mais fortes do servidor
		'chaos': [3264, 3265], 'decoracao': [3132, 3133, 3611, 3613, 6476],
		'agua': 4691, 'lagos': 25,
		'espaco': 14, 'grupo': (1, 2, 2),
		'monstros': {
			8: [('Many Faces', 3), ('Cloak of Terror', 3), ('Branchy Crawler', 2), ('Courage Leech', 2)],
			9: [('Many Faces', 2), ('Cloak of Terror', 2), ('Branchy Crawler', 2), ('Courage Leech', 2), ('Turbulent Elemental', 2)],
			10: [('Cloak of Terror', 2), ('Courage Leech', 2), ('Turbulent Elemental', 3), ('Bony Sea Devil', 3)],
			11: [('Many Faces', 2), ('Turbulent Elemental', 3), ('Bony Sea Devil', 3), ('Courage Leech', 2)],
		},
	},
]


def regioes(livres):
	vistos, lista = set(), []
	for c in livres:
		if c in vistos:
			continue
		reg = {c}
		fila = deque([c])
		vistos.add(c)
		while fila:
			x, y = fila.popleft()
			for v in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)):
				if v in livres and v not in vistos:
					vistos.add(v)
					reg.add(v)
					fila.append(v)
		lista.append(reg)
	return sorted(lista, key=len, reverse=True)


def caverna(rnd, w, h):
	"""Caverna natural (automato celular) com as grutas ligadas por tuneis: devolve os pisos livres."""
	parede = [[(x < 3 or y < 3 or x >= w - 3 or y >= h - 3 or rnd.random() < 0.45) for x in range(w)] for y in range(h)]
	for _ in range(4):
		novo = [[True] * w for _ in range(h)]
		for y in range(3, h - 3):
			for x in range(3, w - 3):
				novo[y][x] = sum(parede[y + dy][x + dx] for dy in (-1, 0, 1) for dx in (-1, 0, 1)) >= 5
		parede = novo
	livres = {(x, y) for y in range(h) for x in range(w) if not parede[y][x]}
	regs = regioes(livres)
	principal = set(regs[0])
	for reg in regs[1:]:
		if len(reg) < 25:
			continue
		# tunel de 2 de largura do ponto mais perto da gruta ate a regiao principal
		amostra = rnd.sample(sorted(reg), min(40, len(reg)))
		alvo = rnd.sample(sorted(principal), min(400, len(principal)))
		a, b = min(((p, q) for p in amostra for q in alvo), key=lambda pq: abs(pq[0][0] - pq[1][0]) + abs(pq[0][1] - pq[1][1]))
		x, y = a
		while (x, y) != b:
			if x != b[0] and (y == b[1] or rnd.random() < 0.5):
				x += 1 if b[0] > x else -1
			else:
				y += 1 if b[1] > y else -1
			for c in ((x, y), (x + 1, y), (x, y + 1)):
				if 3 <= c[0] < w - 3 and 3 <= c[1] < h - 3:
					principal.add(c)
		principal |= reg
	# tira pontas de 1 piso (ficam feias com parede dos dois lados)
	for _ in range(2):
		for (x, y) in list(principal):
			if sum((v in principal) for v in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1))) <= 1:
				principal.discard((x, y))
	return principal


def peca_parede(livre, x, y):
	lados = ''.join(d for d, (dx, dy) in (('N', (0, -1)), ('L', (1, 0)), ('S', (0, 1)), ('O', (-1, 0))) if (x + dx, y + dy) in livre)
	if lados:
		return PAREDE[lados]
	for d, (dx, dy) in (('nl', (1, -1)), ('sl', (1, 1)), ('so', (-1, 1)), ('no', (-1, -1))):
		if (x + dx, y + dy) in livre:
			return PAREDE_DIAG[d]
	return None


def gerar_hunt(cfg, area):
	rnd = random.Random(cfg['semente'])
	x0, y0, w, h = cfg['x0'], cfg['y0'], cfg['w'], cfg['h']
	andares = cfg['andares']
	livres = {z: caverna(rnd, w, h) for z in andares}
	chaos = cfg.get('chaos', CHAOS)
	decoracao = cfg.get('decoracao', DECORACAO)

	# ligacoes entre andares: buraco em cima (x, y), escada embaixo (x, y), piso ao sul livre em cima
	usados = {z: set() for z in andares}
	ligacoes = []
	for z, z2 in zip(andares, andares[1:]):
		cand = [c for c in livres[z] if c in livres[z2] and (c[0], c[1] + 1) in livres[z]
				and all((c[0] + dx, c[1] + dy) in livres[z] for dx in (-1, 0, 1) for dy in (-1, 0, 1))
				and all((c[0] + dx, c[1] + dy) in livres[z2] for dx in (-1, 0, 1) for dy in (-1, 0, 1))]
		rnd.shuffle(cand)
		escolhidos = []
		for c in cand:
			if all(abs(c[0] - e[0]) + abs(c[1] - e[1]) > 35 for e in escolhidos):
				escolhidos.append(c)
			if len(escolhidos) == 3:
				break
		for c in escolhidos:
			ligacoes.append((z, z2, c))
			for dz in (z, z2):
				usados[dz] |= {(c[0] + dx, c[1] + dy) for dx in range(-2, 3) for dy in range(-2, 3)}

	# chegada no primeiro andar: piso livre mais perto do centro com espaco em volta
	z1 = andares[0]
	cx, cy = w // 2, h // 2
	cand = sorted((c for c in livres[z1] if all((c[0] + dx, c[1] + dy) in livres[z1] for dx in (-2, -1, 0, 1, 2) for dy in (-2, -1, 0, 1, 2))
				   and c not in usados[z1]), key=lambda c: abs(c[0] - cx) + abs(c[1] - cy))
	chegada = cand[0]
	usados[z1] |= {(chegada[0] + dx, chegada[1] + dy) for dx in range(-8, 9) for dy in range(-8, 9)}

	# lagos (agua): tirados do chao livre, sem fechar passagens (so em areas bem abertas)
	agua = {z: set() for z in andares}
	for z in andares:
		cand = [c for c in livres[z] if c not in usados[z]
				and all((c[0] + dx, c[1] + dy) in livres[z] for dx in range(-4, 5) for dy in range(-4, 5))]
		rnd.shuffle(cand)
		feitos = []
		for c in cand:
			if len(feitos) >= cfg.get('lagos', 0):
				break
			if any(abs(c[0] - f[0]) + abs(c[1] - f[1]) < 16 for f in feitos):
				continue
			feitos.append(c)
			bx, by = c
			for _ in range(rnd.choice((2, 3, 3, 4))):
				r = rnd.choice((1, 2, 2, 3))
				for dx in range(-r, r + 1):
					for dy in range(-r, r + 1):
						if dx * dx + dy * dy <= r * r + 1 and abs(bx + dx - c[0]) <= 4 and abs(by + dy - c[1]) <= 4:
							agua[z].add((bx + dx, by + dy))
				bx += rnd.randint(-2, 2)
				by += rnd.randint(-2, 2)
		# agua so onde tem espaco (nao fecha passagem) e sem pontas de 1 piso
		agua[z] &= {c for c in livres[z] if all((c[0] + dx, c[1] + dy) in livres[z] for dx in (-2, -1, 0, 1, 2) for dy in (-2, -1, 0, 1, 2))}
		for _ in range(2):
			for c in list(agua[z]):
				if sum((c[0] + dx, c[1] + dy) in agua[z] for _, dx, dy in LADOS) <= 1:
					agua[z].discard(c)
		livres[z] -= agua[z]

	# pisos, paredes e decoracao (visual por tema)
	estilo = cfg.get('estilo', 'terra')
	tema = cfg.get('tema', {'pequeno': decoracao, 'grande': [], 'parede': [], 'luz': [BRASEIRO]})
	agua_id = cfg.get('agua', AGUA)
	bordas = BORDAS.get(agua_id, {})
	praca = {(chegada[0] + dx, chegada[1] + dy) for dx in range(-3, 4) for dy in range(-3, 4)}
	for z in andares:
		livre = livres[z]
		aberto = livre | agua[z]
		# manchas de piso: ruido suave em celulas de 7x7
		celula = {}
		def mancha(x, y):
			k = (x // 7, y // 7)
			if k not in celula:
				celula[k] = rnd.random()
			return celula[k] < 0.3
		bloqueio = set()   # pecas grandes ja postas (nao encostar uma na outra)
		luzes = []
		for (x, y) in agua[z]:
			area.chao(x0 + x, y0 + y, z, agua_id)
		for (x, y) in livre:
			if z == z1 and (x, y) in praca:
				area.chao(x0 + x, y0 + y, z, cfg.get('praca', chaos[0]))
				continue
			if cfg.get('manchas') and mancha(x, y):
				area.chao(x0 + x, y0 + y, z, rnd.choice(cfg['manchas']))
			else:
				area.chao(x0 + x, y0 + y, z, rnd.choice(chaos))
			# margem da agua / pantano
			if bordas:
				lados = ''.join(d for d, dx, dy in LADOS if (x + dx, y + dy) in agua[z])
				if lados:
					if lados in bordas:
						area.item(x0 + x, y0 + y, z, bordas[lados])
					else:
						for d in lados:
							area.item(x0 + x, y0 + y, z, bordas[d])
					continue
				diag = [d for d, dx, dy in DIAGS if (x + dx, y + dy) in agua[z]]
				if diag:
					for d in diag:
						area.item(x0 + x, y0 + y, z, bordas[d])
					continue
			if (x, y) in usados[z]:
				continue
			perto_parede = any((x + dx, y + dy) not in aberto for _, dx, dy in LADOS)
			todo_livre = all((x + dx, y + dy) in livre for dx in (-1, 0, 1) for dy in (-1, 0, 1))
			r = rnd.random()
			if todo_livre and r < 0.012 and tema.get('luz') and all(abs(x - a) + abs(y - b) >= 10 for a, b in luzes):
				area.item(x0 + x, y0 + y, z, rnd.choice(tema['luz']))
				luzes.append((x, y))
				bloqueio.add((x, y))
			elif todo_livre and r < 0.045 and tema.get('grande') and not any((x + dx, y + dy) in bloqueio for dx in (-2, -1, 0, 1, 2) for dy in (-2, -1, 0, 1, 2)):
				area.item(x0 + x, y0 + y, z, rnd.choice(tema['grande']))
				bloqueio.add((x, y))
			elif perto_parede and r < 0.16 and tema.get('parede'):
				peca = rnd.choice(tema['parede'])
				if peca in (386, 387, 390, 391) and not todo_livre:
					peca = rnd.choice([p for p in tema['parede'] if p not in (386, 387, 390, 391)] or [1906])
				area.item(x0 + x, y0 + y, z, peca)
			elif r < 0.07 and tema.get('pequeno'):
				area.item(x0 + x, y0 + y, z, rnd.choice(tema['pequeno']))
		# paredes
		for y in range(h):
			for x in range(w):
				if (x, y) in aberto:
					continue
				if estilo == 'rocha':
					lados = ''.join(d for d, dx, dy in LADOS if (x + dx, y + dy) in aberto)
					if lados:
						peca = MONTANHA[lados]
					else:
						diag = [d for d, dx, dy in DIAGS if (x + dx, y + dy) in aberto]
						peca = MONTANHA_DIAG[diag[0]] if diag else None
					if peca:
						area.chao(x0 + x, y0 + y, z, chaos[0])
						area.item(x0 + x, y0 + y, z, peca)
					else:
						area.chao(x0 + x, y0 + y, z, MONTANHA_MIOLO)
				else:
					peca = peca_parede(aberto, x, y)
					if peca:
						area.chao(x0 + x, y0 + y, z, CHAO_PAREDE)
						area.item(x0 + x, y0 + y, z, peca)
					else:
						area.chao(x0 + x, y0 + y, z, ROCHA)   # rocha macica (nao da para andar)

	# pracinha da chegada: luz nos 4 cantos
	for dx, dy in ((-3, -3), (3, -3), (-3, 3), (3, 3)):
		c = (chegada[0] + dx, chegada[1] + dy)
		if c in livres[z1]:
			area.item(x0 + c[0], y0 + c[1], z1, BRASEIRO)

	for z, z2, (x, y) in ligacoes:
		area.tile(x0 + x, y0 + y, z)['chao'] = BURACO
		area.tile(x0 + x, y0 + y, z)['itens'] = []
		area.tile(x0 + x, y0 + y, z2)['itens'] = []
		area.item(x0 + x, y0 + y, z2, ESCADA)

	# portal de volta, ao lado da chegada
	px, py = chegada[0], chegada[1] - 2
	area.tile(x0 + px, y0 + py, z1)['itens'] = []
	area.item(x0 + px, y0 + py, z1, PORTAL, tele=cfg.get('volta', VOLTA), desc='Volta para perto de Rhyves, ao lado do portal desta hunt.')

	# spawns
	spawns = []
	for z in andares:
		pesos = cfg['monstros'][z]
		total = sum(p for _, p in pesos)
		pontos = [c for c in livres[z] if c not in usados[z]
				  and sum(((c[0] + dx, c[1] + dy) in livres[z]) for dx in (-2, -1, 0, 1, 2) for dy in (-2, -1, 0, 1, 2)) >= 18]
		rnd.shuffle(pontos)
		escolhidos = []
		for c in pontos:
			if all(abs(c[0] - e[0]) + abs(c[1] - e[1]) >= cfg.get('espaco', 12) for e in escolhidos):
				escolhidos.append(c)
		for (x, y) in escolhidos:
			bichos = []
			for _ in range(rnd.choice(cfg.get('grupo', (2, 2, 3)))):
				r = rnd.random() * total
				for nome, p in pesos:
					r -= p
					if r <= 0:
						break
				# posicao do bicho dentro do raio, num piso livre
				for _ in range(20):
					dx, dy = rnd.randint(-2, 2), rnd.randint(-2, 2)
					if (x + dx, y + dy) in livres[z]:
						bichos.append((nome, dx, dy))
						break
			spawns.append((x0 + x, y0 + y, z, bichos))
	chegada_abs = (x0 + chegada[0], y0 + chegada[1], z1)
	return chegada_abs, spawns, ligacoes, {z: len(livres[z]) for z in andares}


def gravar_spawns(n, spawns):
	linhas = []
	for (x, y, z, bichos) in spawns:
		if not bichos:
			continue
		corpo = '\n'.join('\t\t<monster name="%s" x="%d" y="%d" z="%d" spawntime="30" />' % (nome, dx, dy, z) for nome, dx, dy in bichos)
		linhas.append('\t<spawn centerx="%d" centery="%d" centerz="%d" radius="3">\n%s\n\t</spawn>' % (x, y, z, corpo))
	s = open(SPAWN, encoding='latin-1').read()
	ini, fim = '<!-- HUNT %d INICIO -->' % n, '<!-- HUNT %d FIM -->' % n
	s = re.sub(r'\n?\t' + re.escape(ini) + r'.*?' + re.escape(fim), '', s, flags=re.S)
	i = s.rfind('</spawns>')
	s = s[:i].rstrip() + '\n\t' + ini + '\n' + '\n'.join(linhas) + '\n\t' + fim + '\n' + s[i:]
	open(SPAWN, 'w', encoding='latin-1').write(s)


def gravar_caverna_lua(cfg, chegada):
	s = open(CAVERNAS, encoding='latin-1').read()
	nova = '\t[%d]%s= {nome = "%s", level = %d, destino = Position(%d, %d, %d)},' % (
		cfg['n'], ' ' * (3 - len(str(cfg['n']))), cfg['nome'], cfg['level'], chegada[0], chegada[1], chegada[2])
	s, n = re.subn(r'\t\[%d\]\s*= \{[^\n]*\},' % cfg['n'], nova, s)
	assert n == 1
	open(CAVERNAS, 'w', encoding='latin-1').write(s)


if __name__ == '__main__':
	area = Area()
	resumo = []
	for cfg in HUNTS:
		chegada, spawns, ligacoes, pisos = gerar_hunt(cfg, area)
		gravar_spawns(cfg['n'], spawns)
		gravar_caverna_lua(cfg, chegada)
		bichos = sum(len(b) for *_, b in spawns)
		por_andar = {z: sum(len(b) for (_, _, zz, b) in spawns if zz == z) for z in cfg['andares']}
		resumo.append('Hunt %d (%s): chegada %s, pisos por andar %s, %d ligacoes, %d spawns, %d monstros %s' % (
			cfg['n'], cfg['nome'], chegada, pisos, len(ligacoes), len(spawns), bichos, por_andar))
	tirados = gravar_mapa(MAPA, area)
	print('mapa gravado (%d tiles; blocos antigos tirados: %d)' % (len(area.tiles), tirados))
	print('\n'.join(resumo))
