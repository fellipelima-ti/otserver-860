#!/usr/bin/env python3
"""
FolgaOt - cria a cidade VIP Folgaria do zero e grava no mapa.

Uso (na pasta do servidor):  python3 tools/criar_folgaria.py
  - le data/world/forgotten.otbm, tira a Folgaria antiga (se houver) e grava a nova;
  - cidade 24 "Folgaria" com templo em TEMPLO;
  - casas em data/world/forgotten-house.xml, NPCs e treinadores em forgotten-spawn.xml
    (entre os marcadores FOLGARIA), NPCs em data/npc/*.xml.
Depois, para guardar no repositorio: xz -T0 -6 -k -f data/world/forgotten.otbm
"""
import random
import re
import struct
import sys

sys.path.insert(0, __file__.rsplit('/', 1)[0])
from juntar_mapas import Leitor, escapar, START, END, T_MAPDATA, T_TILEAREA, T_TILE, T_ITEM, T_TOWNS, T_TOWN, T_HOUSETILE  # noqa: E402

MAPA = 'data/world/forgotten.otbm'
SPAWN = 'data/world/forgotten-spawn.xml'
CASAS = 'data/world/forgotten-house.xml'

X0, Y0, Z = 1100, 1100, 7        # canto de cima/esquerda da cidade
W, H = 64, 56
TOWN_ID, TOWN_NOME = 24, 'Folgaria'
CASA_ID0 = 30001                 # numeros das casas da Folgaria
ALUGUEL = 100000
AID_CAVERNA = 47900              # portais das cavernas: 47901..47912
THAIS_TEMPLO = (32369, 32241, 7)

# atributos do OTBM (src/item.h, src/iomap.h)
A_FLAGS, A_AID, A_TEXT, A_TELE, A_ITEM, A_DEPOT, A_DOOR = 3, 4, 6, 8, 9, 10, 14
PZ = 1

# pecas
GRAMA, RUA, MADEIRA, MARMORE, PEDRA, MARMORE_PRETO = 4526, 724, 405, 406, 424, 407
ARVORES = [2700, 2701, 2702, 2703, 2705, 2706, 2707, 2708]
FLORES = [2740, 2742, 2743, 2745, 2767]
P_NO, P_NE, P_SE, P_SO, P_H, P_V = 1027, 1028, 1029, 1030, 1026, 1025
PORTA_V, PORTA_H = 1219, 1221     # porta fechada em parede vertical / horizontal
POSTE, BANCO_H, FONTE = 1480, 1662, (1360, 1361, 1362, 1363)
ESTATUA, PEDRA_AZUL, PEDRA_VERMELHA, PORTAL = 1442, 1354, 1355, 1387
BALCAO, LOCKER, CORREIO, MESA, CADEIRA, BRASEIRO, TAPETE = 1620, 2589, 2593, 1614, 1666, 1484, 1794

random.seed(24)
tiles = {}   # (x, y) relativo -> dict


def tile(x, y):
	return tiles.setdefault((x, y), {'chao': GRAMA, 'itens': [], 'flags': 0, 'casa': None})


def chao(x0, y0, x1, y1, cid, flags=0):
	for x in range(x0, x1 + 1):
		for y in range(y0, y1 + 1):
			t = tile(x, y)
			t['chao'] = cid
			t['flags'] |= flags


def item(x, y, iid, **at):
	tile(x, y)['itens'].append((iid, at))


def predio(x0, y0, x1, y1, piso, portas=(), pz=True, casa=None):
	"""Retangulo com paredes de tijolo; portas: lista de (x, y) na parede (vira porta ou vao)."""
	chao(x0, y0, x1, y1, piso, PZ if pz else 0)
	portas = {(p[0], p[1]): p[2] if len(p) > 2 else 'porta' for p in portas}
	for x in range(x0, x1 + 1):
		for y in (y0, y1):
			if (x, y) in portas:
				continue
			if x == x0:
				item(x, y, P_NO if y == y0 else P_SO)
			elif x == x1:
				item(x, y, P_NE if y == y0 else P_SE)
			else:
				item(x, y, P_H)
	for y in range(y0 + 1, y1):
		for x in (x0, x1):
			if (x, y) not in portas:
				item(x, y, P_V)
	for (x, y), tipo in portas.items():
		if tipo == 'porta':
			vertical = x in (x0, x1)
			at = {}
			if casa is not None:
				at['porta_casa'] = 1
			item(x, y, PORTA_V if vertical else PORTA_H, **at)
	if casa is not None:
		for x in range(x0 + 1, x1):
			for y in range(y0 + 1, y1):
				tiles[(x, y)]['casa'] = casa
		for (x, y), tipo in portas.items():
			tiles[(x, y)]['casa'] = casa


# ---------------------------------------------------------------- planta
chao(0, 0, W - 1, H - 1, GRAMA)
# borda de arvores (2 de largura) - ninguem sai da ilha
for x in range(W):
	for y in range(H):
		if x < 2 or y < 2 or x >= W - 2 or y >= H - 2:
			item(x, y, random.choice(ARVORES))

# ruas
chao(30, 2, 33, 53, RUA)          # avenida norte-sul
chao(2, 26, 61, 29, RUA)          # avenida leste-oeste
chao(22, 20, 41, 35, RUA)         # praca
chao(42, 30, 43, 52, RUA)         # rua das casas
chao(52, 30, 52, 51, RUA)         # beco entre as casas
chao(10, 15, 13, 25, RUA)         # rua do depot
chao(10, 30, 13, 35, RUA)         # rua dos treinadores
chao(46, 21, 49, 25, RUA)         # rua das lojas
chao(42, 4, 43, 25, RUA)          # rua entre o templo e as lojas
chao(42, 11, 61, 11, RUA)         # rua na frente das lojas

# fonte e decoracao da praca
fx, fy = 31, 27
for (dx, dy), iid in zip(((0, 0), (1, 0), (0, 1), (1, 1)), FONTE):  # como as fontes de Carlin
	item(fx + dx, fy + dy, iid)
for x, y in ((24, 22), (39, 22), (24, 33), (39, 33), (28, 25), (35, 25), (28, 31), (35, 31)):
	item(x, y, POSTE)
for x in (25, 26, 37, 38):
	item(x, 24, BANCO_H)
	item(x, 31, BANCO_H)
for x, y in ((23, 21), (40, 21), (23, 34), (40, 34)):
	item(x, y, ESTATUA)

PREDIOS = []

# A) Templo (PZ) - portal de volta para Thais
predio(22, 4, 41, 17, MARMORE, portas=[(31, 17, 'vao'), (32, 17, 'vao')])
chao(31, 6, 32, 16, MARMORE_PRETO, PZ)
for y in range(7, 17):
	esq, dir_ = (1794, 1796) if y == 7 else ((1800, 1802) if y == 16 else (1797, 1799))
	item(31, y, esq)
	item(32, y, dir_)
TEMPLO = (31 + X0, 11 + Y0, Z)
item(31, 6, PORTAL, tele=THAIS_TEMPLO)
item(32, 6, PORTAL, tele=THAIS_TEMPLO)
for x, y in ((25, 7), (38, 7), (25, 14), (38, 14)):
	item(x, y, PEDRA_AZUL if y == 7 else PEDRA_VERMELHA)
for x, y in ((23, 5), (40, 5), (23, 16), (40, 16)):
	item(x, y, BRASEIRO)
for x in (26, 28, 35, 37):
	item(x, 10, ESTATUA)

# B) Depot e Banco (PZ)
predio(3, 4, 20, 14, PEDRA, portas=[(11, 14, 'vao'), (12, 14, 'vao')])
for x in range(5, 19):
	item(x, 6, BALCAO)
	if x % 2 == 1:
		item(x, 6, LOCKER, depot=TOWN_ID)
item(14, 13, CORREIO)
item(4, 13, BRASEIRO)
item(19, 13, BRASEIRO)
for y in range(8, 12):
	item(16, y, BALCAO)       # balcao do banco

# C) Loja de pocoes (PZ)
predio(44, 4, 52, 10, MADEIRA, portas=[(48, 10)])
for x in range(45, 52):
	item(x, 7, BALCAO)
# D) Loja de runas e magia (PZ)
predio(53, 4, 61, 10, MADEIRA, portas=[(56, 10), (57, 10, 'vao')])
for x in range(54, 61):
	item(x, 7, BALCAO)
# E) Loja de equipamentos (PZ)
predio(44, 12, 61, 20, MADEIRA, portas=[(47, 20), (48, 20, 'vao')])
for x in range(45, 61):
	item(x, 15, BALCAO)

# F) Arena dos bosses (PZ): os portais dos bosses sao criados pelo servidor (bosses.lua)
predio(3, 16, 9, 24, MARMORE_PRETO, portas=[(9, 20, 'vao')])
ARENA_PORTAIS = [(5 + X0, 18 + Y0, Z), (5 + X0, 22 + Y0, Z)]
for x, y in ((4, 17), (8, 17), (4, 23), (8, 23)):
	item(x, y, BRASEIRO)

# G) Treinadores (sem PZ: e preciso atacar)
predio(3, 31, 21, 51, PEDRA, portas=[(11, 31, 'vao'), (12, 31, 'vao')], pz=False)
TREINOS = []
for y in (35, 40, 45, 49):
	for x in (6, 10, 14, 18):
		TREINOS.append((x, y))
for x, y in ((4, 32), (20, 32), (4, 50), (20, 50)):
	item(x, y, BRASEIRO)

# H) Casa do Jai da Boavista: o guia das hunts (os portais ficam espalhados pela cidade)
predio(22, 38, 41, 52, MADEIRA, portas=[(31, 38), (32, 38)])
for y in range(39, 52):
	esq, dir_ = (1794, 1796) if y == 39 else ((1800, 1802) if y == 51 else (1797, 1799))
	item(31, y, esq)
	item(32, y, dir_)
for x, y in ((23, 39), (40, 39), (23, 51), (40, 51), (23, 45), (40, 45)):
	item(x, y, BRASEIRO)
for x, y in ((26, 44), (37, 44)):
	item(x, y, ESTATUA)

# Portais das 6 hunts, um em cada canto da cidade (bem longe um do outro)
# numero: (x, y relativo, onde fica - o Jai le esta descricao)
PORTAIS_HUNT = {
	1: (12, 2, 'no noroeste, atras do depot'),
	2: (57, 2, 'no nordeste, atras das lojas'),
	3: (3, 27, 'no fim da avenida, a oeste'),
	4: (60, 27, 'no fim da avenida, a leste'),
	5: (53, 53, 'no sudeste, atras das casas'),
	6: (31, 53, 'no sul, atras da minha casa'),
}
CAVERNAS = []
for n, (x, y, onde) in PORTAIS_HUNT.items():
	tiles[(x, y)]['itens'] = []
	item(x, y, PORTAL, aid=AID_CAVERNA + n, desc='Portal da hunt %d. O Jai da Boavista sabe para onde ele leva.' % n)
	for dx in (-1, 1):
		t = tile(x + dx, y)
		t['itens'] = [i for i in t['itens'] if i[0] in ARVORES]
		if not t['itens']:
			item(x + dx, y, BRASEIRO)
	CAVERNAS.append((x + X0, y + Y0, Z))

# I) Casas (6), com porta para a rua (x 43) ou para o beco (x 52)
CASAS_DEF = []
cid = CASA_ID0
for (x0, x1, lado) in ((44, 51, 'o'), (53, 60, 'o')):
	for (y0, y1) in ((32, 37), (39, 44), (46, 51)):
		porta = (x0, (y0 + y1) // 2)
		predio(x0, y0, x1, y1, MADEIRA, portas=[porta], casa=cid)
		entrada = (porta[0] - 1 + X0, porta[1] + Y0, Z)
		CASAS_DEF.append((cid, entrada, (x1 - x0 - 1) * (y1 - y0 - 1)))
		cid += 1

# flores e arbustos soltos na grama (depois dos predios, so na grama livre)
for (x, y), t in list(tiles.items()):
	if t['chao'] == GRAMA and not t['itens'] and random.random() < 0.07:
		item(x, y, random.choice(FLORES))

# NPCs (posicao relativa) e o que vendem
NPCS = [
	('Sacerdotisa Celeste', (34, 9), 'global/Amanda.lua', 136, None),
	('Banqueiro Augusto', (17, 9), 'global/Naji.lua', 128, None),
	('Alquimista Lia', (48, 6), 'default.lua', 136, 'pocoes'),
	('Mago Teodoro', (57, 6), 'default.lua', 130, 'runas'),
	('Armeiro Bruno', (52, 14), 'default.lua', 131, 'equipamento'),
	('Guia Marina', (29, 23), 'default.lua', 140, None),
	('Jai da Boavista', (34, 41), 'jai.lua', 146, None),
]


# ---------------------------------------------------------------- OTBM
def u16(v): return struct.pack('<H', v)
def u32(v): return struct.pack('<I', v)


def no_item(iid, at):
	pr = u16(iid)
	if 'aid' in at:
		pr += bytes([A_AID]) + u16(at['aid'])
	if 'depot' in at:
		pr += bytes([A_DEPOT]) + u16(at['depot'])
	if 'tele' in at:
		x, y, z = at['tele']
		pr += bytes([A_TELE]) + u16(x) + u16(y) + bytes([z])
	if 'desc' in at:
		txt = at['desc'].encode('latin-1')
		pr += bytes([7]) + u16(len(txt)) + txt  # ATTR_DESC
	if 'porta_casa' in at:
		pr += bytes([A_DOOR]) + bytes([at['porta_casa']])
	return bytes([START, T_ITEM]) + escapar(pr) + bytes([END])


def gerar_area():
	bx, by = (X0 + 0) & 0xFF00, (Y0 + 0) & 0xFF00
	assert X0 + W - 1 - bx < 256 and Y0 + H - 1 - by < 256
	out = bytearray([START, T_TILEAREA]) + escapar(u16(bx) + u16(by) + bytes([Z]))
	for (x, y), t in sorted(tiles.items()):
		ax, ay = X0 + x - bx, Y0 + y - by
		casa = t['casa']
		if casa is not None:
			pr = bytes([ax, ay]) + u32(casa)
			tipo = T_HOUSETILE
		else:
			pr = bytes([ax, ay])
			tipo = T_TILE
		flags = t['flags'] | (PZ if casa is not None else 0)
		if flags:
			pr += bytes([A_FLAGS]) + u32(flags)
		pr += bytes([A_ITEM]) + u16(t['chao'])
		out += bytes([START, tipo]) + escapar(pr)
		for iid, at in t['itens']:
			out += no_item(iid, at)
		out += bytes([END])
	out += bytes([END])
	return bytes(out), (bx, by, Z)


def no_town():
	nome = TOWN_NOME.encode('latin-1')
	pr = u32(TOWN_ID) + u16(len(nome)) + nome + u16(TEMPLO[0]) + u16(TEMPLO[1]) + bytes([TEMPLO[2]])
	return bytes([START, T_TOWN]) + escapar(pr) + bytes([END])


def gravar_mapa():
	area, base = gerar_area()
	L = Leitor(MAPA)
	d = L.d
	out = bytearray(d[:4])
	assert d[L.p] == START
	L.p += 2
	root = L.props_ate_filho()
	out += bytes([START, 0]) + escapar(root)
	assert d[L.p] == START and d[L.p + 1] == T_MAPDATA
	L.p += 2
	md = L.props_ate_filho()
	out += bytes([START, T_MAPDATA]) + escapar(md)
	out += area
	tirados = 0
	while d[L.p] == START:
		tipo = d[L.p + 1]
		if tipo == T_TILEAREA:
			ini = L.p
			L.p += 2
			x, y, z = struct.unpack('<HHB', L.ler_props(5))
			L.p = ini
			cru = L.pular_no_cru()
			if (x, y, z) == base:
				tirados += 1
				continue
			out += cru
		elif tipo == T_TOWNS:
			L.p += 2
			L.props_ate_filho()
			out += bytes([START, T_TOWNS])
			while d[L.p] == START:
				ini = L.p
				L.p += 2
				tid = struct.unpack('<I', L.ler_props(4))[0]
				L.p = ini
				cru = L.pular_no_cru()
				if tid != TOWN_ID:
					out += cru
			out += no_town()
			assert d[L.p] == END
			L.p += 1
			out += bytes([END])
		else:
			out += L.pular_no_cru()
	out += d[L.p:]
	open(MAPA, 'wb').write(out)
	print('mapa gravado: %d tiles da Folgaria (areas antigas tiradas: %d)' % (len(tiles), tirados))


# ---------------------------------------------------------------- XMLs
def trocar_bloco(caminho, fim_tag, bloco):
	s = open(caminho, encoding='latin-1').read()
	s = re.sub(r'\n?\t<!-- FOLGARIA INICIO -->.*?<!-- FOLGARIA FIM -->', '', s, flags=re.S)
	i = s.rfind(fim_tag)
	s = s[:i].rstrip() + '\n\t<!-- FOLGARIA INICIO -->\n' + bloco + '\n\t<!-- FOLGARIA FIM -->\n' + s[i:]
	open(caminho, 'w', encoding='latin-1').write(s)


def gravar_spawns():
	linhas = []
	for nome, (x, y), *_ in NPCS:
		linhas.append('\t<spawn centerx="%d" centery="%d" centerz="%d" radius="1">\n\t\t<npc name="%s" x="0" y="0" z="%d" spawntime="60" />\n\t</spawn>' % (x + X0, y + Y0, Z, nome, Z))
	for x, y in TREINOS:
		linhas.append('\t<spawn centerx="%d" centery="%d" centerz="%d" radius="1">\n\t\t<monster name="Boneco de Treino" x="0" y="0" z="%d" spawntime="10" />\n\t</spawn>' % (x + X0, y + Y0, Z, Z))
	trocar_bloco(SPAWN, '</spawns>', '\n'.join(linhas))


def gravar_casas():
	linhas = []
	for n, (cid, (ex, ey, ez), tam) in enumerate(CASAS_DEF, 1):
		linhas.append('\t<house name="Folgaria, Casa VIP %d" houseid="%d" entryx="%d" entryy="%d" entryz="%d" rent="%d" townid="%d" size="%d" />' % (n, cid, ex, ey, ez, ALUGUEL, TOWN_ID, tam))
	trocar_bloco(CASAS, '</houses>', '\n'.join(linhas))


def nomes_itens():
	ids = {}
	for m in re.finditer(r'<item (?:id="(\d+)"|fromid="(\d+)" toid="(\d+)")[^>]*?name="([^"]*)"', open('data/items/items.xml', encoding='latin-1').read()):
		ids.setdefault(m.group(4).lower(), int(m.group(1) or m.group(2)))
	return ids


LOJAS = {
	'pocoes': ([('health potion', 45), ('strong health potion', 100), ('great health potion', 190), ('ultimate health potion', 310),
				('mana potion', 50), ('strong mana potion', 80), ('great mana potion', 120), ('great spirit potion', 190)],
			   [('empty potion flask', 5)]),
	'runas': ([('sudden death rune', 325), ('great fireball rune', 180), ('avalanche rune', 180), ('ultimate healing rune', 175),
			   ('intense healing rune', 95), ('heavy magic missile rune', 125), ('explosion rune', 190), ('magic wall rune', 350),
			   ('paralyse rune', 700), ('blank rune', 10), ('wand of inferno', 15000), ('hailstorm rod', 15000),
			   ('wand of starstorm', 18000), ('underworld rod', 22000)], []),
	'equipamento': ([('crown armor', 20000), ('crown legs', 15000), ('crown helmet', 5000), ('crown shield', 10000),
					 ('fire sword', 20000), ('dragon lance', 25000), ('royal crossbow', 30000), ('steel boots', 30000)],
					[('magic plate armor', 90000), ('golden armor', 20000), ('crown armor', 12000), ('demon helmet', 40000),
					 ('golden legs', 30000), ('crown legs', 12000), ('mastermind shield', 50000), ('demon shield', 30000),
					 ('fire axe', 8000), ('magic sword', 90000), ('giant sword', 17000), ('dragon lance', 9000),
					 ('boots of haste', 30000), ('steel boots', 30000), ('royal helmet', 30000), ('warrior helmet', 5000)]),
}

FALAS = {
	'Sacerdotisa Celeste': ('Paz, |PLAYERNAME|. Bem-vindo ao templo de Folgaria, a cidade VIP. Diga {bless} para as bencaos ou {heal} se estiver ferido.', 'Que a luz de Folgaria te acompanhe.'),
	'Banqueiro Augusto': ('Ola, |PLAYERNAME|! Agencia VIP do Banco Folga. Diga {depositar}, {sacar}, {saldo}, {transferir} ou {trocar}.', 'O Banco Folga agradece, |PLAYERNAME|!'),
	'Alquimista Lia': ('Ola, |PLAYERNAME|! Pocoes fresquinhas para a sua cacada. Diga {trade} ou {loja}.', 'Boa cacada, |PLAYERNAME|!'),
	'Mago Teodoro': ('Saudacoes, |PLAYERNAME|. Runas, wands e rods da melhor qualidade. Diga {trade} ou {loja}.', 'Que sua mana nunca acabe, |PLAYERNAME|!'),
	'Armeiro Bruno': ('Bem-vindo, |PLAYERNAME|! Compro e vendo armas e armaduras. Diga {trade} ou {loja}.', 'Volte com mais loot, |PLAYERNAME|!'),
	'Jai da Boavista': ('Ola, |PLAYERNAME|! Eu sou Jai da Boavista e conheco as 6 hunts da Folgaria. Os portais ficam espalhados pela cidade: diga {hunts} que eu te conto onde fica cada um.', 'Boa cacada, |PLAYERNAME|! Volte inteiro.'),
	'Guia Marina': ('Bem-vinda a Folgaria, a cidade VIP, |PLAYERNAME|! Templo ao norte, depot e banco a oeste, lojas a leste, treinadores e arena dos bosses a oeste, casas a leste e, ao sul, a casa do Jai da Boavista, que conta onde fica o portal de cada hunt.', 'Aproveite Folgaria, |PLAYERNAME|!'),
}


def gravar_npcs():
	ids = nomes_itens()
	faltou = []
	for nome, _pos, script, look, loja in NPCS:
		saudacao, despedida = FALAS[nome]
		params = ['\t\t<parameter key="message_greet" value="%s" />' % saudacao,
				  '\t\t<parameter key="message_farewell" value="%s" />' % despedida,
				  '\t\t<parameter key="message_walkaway" value="%s" />' % despedida]
		if loja:
			compra, venda = LOJAS[loja]
			def lista(itens):
				partes = []
				for n, preco in itens:
					if n in ids:
						partes.append('%s,%d,%d' % (n, ids[n], preco))
					else:
						faltou.append(n)
				return ';'.join(partes)
			params.insert(0, '\t\t<parameter key="module_shop" value="1" />')
			params.append('\t\t<parameter key="message_sendtrade" value="Claro, de uma olhada." />')
			if compra:
				params.append('\t\t<parameter key="shop_buyable" value="%s" />' % lista(compra))
			if venda:
				params.append('\t\t<parameter key="shop_sellable" value="%s" />' % lista(venda))
		xml = ('<?xml version="1.0" encoding="UTF-8"?>\n<npc name="%s" script="%s" walkinterval="0" floorchange="0">\n'
			   '\t<health now="100" max="100" />\n\t<look type="%d" head="78" body="94" legs="79" feet="114" addons="3" />\n'
			   '\t<parameters>\n%s\n\t</parameters>\n</npc>\n') % (nome, script, look, '\n'.join(params))
		open('data/npc/%s.xml' % nome, 'w', encoding='utf-8').write(xml)
	if faltou:
		print('itens nao encontrados nas lojas:', ', '.join(sorted(set(faltou))))


if __name__ == '__main__':
	gravar_mapa()
	gravar_spawns()
	gravar_casas()
	gravar_npcs()
	print('templo:', TEMPLO)
	print('portais dos bosses:', ARENA_PORTAIS)
	print('portais das cavernas:', CAVERNAS[0], '...', CAVERNAS[-1])
	print('area da cidade: de', (X0, Y0), 'ate', (X0 + W - 1, Y0 + H - 1))
