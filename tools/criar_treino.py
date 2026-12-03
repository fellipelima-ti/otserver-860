#!/usr/bin/env python3
"""
FolgaOt - gera o Centro de Treino VIP (treino de skill online) e grava no mapa.

Uso (na pasta do servidor):  python3 tools/criar_treino.py
  - predio de pedra com varios andares; cada andar tem fileiras de cabines: em cada cabine fica um
    "Saco de Pancada" (monstro parado, nao morre, nao bate) e o lugar do jogador na frente;
  - andares ligados por buraco (desce) e escada (sobe) no corredor da esquerda;
  - em cada andar, um portal de volta para Thais;
  - todos os pisos sao zona sem PvP (ninguem ataca ninguem);
  - spawns dos sacos em data/world/forgotten-spawn.xml (marcadores CENTRO DE TREINO).
O portal de entrada (Thais) e criado pelo servidor ao ligar: data/scripts/helblazer/treino_online.lua.
Depois, para guardar no repositorio: xz -T0 -6 -k -f data/world/forgotten.otbm
"""
import re
import sys

sys.path.insert(0, __file__.rsplit('/', 1)[0])
from otbm_escrita import Area, gravar_mapa  # noqa: E402

MAPA = 'data/world/forgotten.otbm'
SPAWN = 'data/world/forgotten-spawn.xml'
LUA = 'data/lib/core/helblazer_treino.lua'

X0, Y0 = 1030, 1100           # canto do predio (bloco 1024,1024 do mapa: vazio)
ANDARES = [7, 8, 9, 10]       # andares (7 = chegada)
BLOCOS = 3                    # blocos de cabines por andar (cada bloco = 2 fileiras viradas para um corredor)
CABINES = 20                  # cabines por fileira
VOLTA = (32353, 32220, 7)     # Thais, na frente do portal de entrada

PISO, BURACO, ESCADA, PORTAL, BRASEIRO = 424, 383, 1386, 1387, 1484
PISOS = {7: 406, 8: 405, 9: 407, 10: 414}   # piso de cada andar (marmore branco, madeira, marmore preto, ladrilho)
# tapete vermelho em 9 pecas: cantos, bordas e meio
TAPETE = {'tl': 1794, 't': 1795, 'tr': 1796, 'l': 1797, 'm': 1798, 'r': 1799, 'bl': 1800, 'b': 1801, 'br': 1802}
LAMPADA_H = 2038        # lampada acesa, parede horizontal
TAPECARIA_V = [1868, 1871]  # tapecarias vermelha e azul, parede vertical
BANDEIRA_H = 1435       # bandeira vermelha, parede horizontal
PLACA_V = 1430          # placa de parede (vertical)
ESTATUA = 1448          # estatua de anjo
PAREDE_H, PAREDE_V, PAREDE_CANTO, PAREDE_POSTE = 1050, 1049, 1053, 1051
NOPVP = 4  # flag de piso: zona sem PvP
SACO = 'Saco de Pancada'


def planta():
	"""Devolve (largura, altura, paredes, sacos, jogadores) de um andar, em coordenadas relativas."""
	# colunas: 0 parede | 1-2 corredor vertical | 3 parede | cabines em 4,6,8... com paredes nas impares | parede final
	largura = 4 + CABINES * 2 + 1
	# cada bloco: parede, saco, jogador, corredor, corredor, jogador, saco (e a parede do proximo bloco)
	altura = 1 + BLOCOS * 7
	paredes, sacos, jogadores = set(), [], []
	for x in range(largura):
		paredes.add((x, 0))
		paredes.add((x, altura - 1))
	for y in range(altura):
		paredes.add((0, y))
		paredes.add((largura - 1, y))
	for b in range(BLOCOS):
		yb = b * 7
		paredes |= {(x, yb) for x in range(3, largura)}
		for y in (yb + 1, yb + 2, yb + 5, yb + 6):
			paredes.add((3, y))
			for i in range(CABINES):
				paredes.add((5 + 2 * i, y))
		for i in range(CABINES):
			x = 4 + 2 * i
			sacos += [(x, yb + 1), (x, yb + 6)]
			jogadores += [(x, yb + 2), (x, yb + 5)]
	# entrada de cada corredor horizontal (abre a parede da coluna 3)
	for b in range(BLOCOS):
		for y in (b * 7 + 3, b * 7 + 4):
			paredes.discard((3, y))
	return largura, altura, paredes, sacos, jogadores


def peca(paredes, x, y):
	h = (x - 1, y) in paredes or (x + 1, y) in paredes
	v = (x, y - 1) in paredes or (x, y + 1) in paredes
	if h and v:
		return PAREDE_CANTO
	if h:
		return PAREDE_H
	if v:
		return PAREDE_V
	return PAREDE_POSTE


def tapete(area, z, x0, y0, x1, y1, pular=()):
	"""Tapete vermelho no retangulo (x0, y0)-(x1, y1), em coordenadas relativas."""
	for x in range(x0, x1 + 1):
		for y in range(y0, y1 + 1):
			if (x, y) in pular:
				continue
			v = 't' if y == y0 else ('b' if y == y1 else '')
			h = 'l' if x == x0 else ('r' if x == x1 else '')
			area.item(X0 + x, Y0 + y, z, TAPETE[(v + h) or 'm'])


def decorar(area, z, largura, altura, paredes):
	"""Tapetes nos corredores, lampadas em cima das cabines, bandeiras, tapecarias e a placa do andar."""
	n = ANDARES.index(z) + 1
	meio = altura // 2
	# corredor da esquerda: tapete (menos onde tem buraco, braseiro e portal)
	pular = {(1, 1), (1, altura - 2), (2, meio + 1), (1, 2), (1, altura - 4)}
	tapete(area, z, 1, 1, 2, altura - 2, pular)
	for b in range(BLOCOS):
		yb = b * 7
		# corredor de cada bloco de cabines
		tapete(area, z, 4, yb + 3, largura - 2, yb + 4)
		# lampada acesa na parede em cima de cada saco (ilumina as cabines)
		for i in range(CABINES):
			area.item(X0 + 4 + 2 * i, Y0 + yb, z, LAMPADA_H)
	# parede de cima do corredor da esquerda: bandeiras
	for x in (1, 2):
		area.item(X0 + x, Y0, z, BANDEIRA_H)
	# parede da esquerda: tapecarias alternadas e a placa do andar na chegada
	for y in range(2, altura - 2, 3):
		if y not in (meio, meio + 1):
			area.item(X0, Y0 + y, z, TAPECARIA_V[(y // 3) % 2])
	area.item(X0, Y0 + meio, z, PLACA_V, desc='Centro de Treino VIP - andar %d de %d. Buraco desce, escada sobe.' % (n, len(ANDARES)))
	# estatua de anjo ao lado da chegada
	area.item(X0 + 1, Y0 + meio - 1, z, ESTATUA)


def main():
	largura, altura, paredes, sacos, jogadores = planta()
	area = Area()
	for z in ANDARES:
		for x in range(largura):
			for y in range(altura):
				area.chao(X0 + x, Y0 + y, z, PISOS.get(z, PISO), NOPVP)
				if (x, y) in paredes:
					area.item(X0 + x, Y0 + y, z, peca(paredes, x, y))
		decorar(area, z, largura, altura, paredes)
	# ligacoes entre andares no corredor da esquerda (buraco desce, escada sobe para o piso de baixo dela)
	for z, z2 in zip(ANDARES, ANDARES[1:]):
		hx, hy = 1, 2 if z % 2 else altura - 4
		area.tile(X0 + hx, Y0 + hy, z)['chao'] = BURACO
		area.item(X0 + hx, Y0 + hy, z2, ESCADA)
	# portal de volta para Thais em cada andar e a chegada
	chegada = (X0 + 2, Y0 + altura // 2, ANDARES[0])
	for z in ANDARES:
		area.item(X0 + 2, Y0 + altura // 2 + 1, z, PORTAL, tele=VOLTA, desc='Volta para Thais.')
		area.item(X0 + 1, Y0 + 1, z, BRASEIRO)
		area.item(X0 + 1, Y0 + altura - 2, z, BRASEIRO)
	tirados = gravar_mapa(MAPA, area)

	linhas = []
	for z in ANDARES:
		for (x, y) in sacos:
			linhas.append('\t<spawn centerx="%d" centery="%d" centerz="%d" radius="0">\n\t\t<monster name="%s" x="0" y="0" z="%d" spawntime="10" />\n\t</spawn>' % (
				X0 + x, Y0 + y, z, SACO, z))
	s = open(SPAWN, encoding='latin-1').read()
	s = re.sub(r'\n?\t<!-- CENTRO DE TREINO INICIO -->.*?<!-- CENTRO DE TREINO FIM -->', '', s, flags=re.S)
	i = s.rfind('</spawns>')
	s = s[:i].rstrip() + '\n\t<!-- CENTRO DE TREINO INICIO -->\n' + '\n'.join(linhas) + '\n\t<!-- CENTRO DE TREINO FIM -->\n' + s[i:]
	open(SPAWN, 'w', encoding='latin-1').write(s)

	open(LUA, 'w', encoding='latin-1').write(
		'-- FolgaOt: Centro de Treino VIP (gerado por tools/criar_treino.py; nao edite a mao)\n'
		'HELBLAZER_TREINO = {\n'
		'\tchegada = Position(%d, %d, %d),\n'
		'\tde = {x = %d, y = %d}, ate = {x = %d, y = %d}, andares = {%s},\n'
		'\tcabines = %d,\n'
		'}\n' % (chegada[0], chegada[1], chegada[2], X0, Y0, X0 + largura - 1, Y0 + altura - 1,
			', '.join(str(z) for z in ANDARES), len(jogadores) * len(ANDARES)))
	print('Centro de Treino: %dx%d por andar, %d andares, %d cabines (%d por andar); chegada %s; blocos tirados: %d' % (
		largura, altura, len(ANDARES), len(jogadores) * len(ANDARES), len(jogadores), chegada, tirados))


if __name__ == '__main__':
	main()
