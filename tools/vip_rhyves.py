#!/usr/bin/env python3
"""
FolgaOt - Rhyves como cidade VIP (substitui a Folgaria).

Uso (na pasta do servidor):  python3 tools/vip_rhyves.py
  - tira a Folgaria do mapa (bloco 1024,1024 andar 7 e a cidade 24), as casas e os spawns dela;
  - poe os portais das 6 hunts nas posicoes escolhidas (pode rodar de novo: nao duplica);
  - poe os NPCs VIP em Rhyves (spawns entre os marcadores VIP RHYVES).
Os portais dos bosses sao criados pelo servidor (data/scripts/helblazer/bosses.lua).
Depois rode: python3 tools/criar_hunts.py  (portais de volta) e comprima o mapa:
  xz -T0 -6 -k -f data/world/forgotten.otbm
"""
import re
import sys

sys.path.insert(0, __file__.rsplit('/', 1)[0])
from otbm_escrita import editar_mapa, ler_regiao  # noqa: E402

MAPA = 'data/world/forgotten.otbm'
SPAWN = 'data/world/forgotten-spawn.xml'
CASAS = 'data/world/forgotten-house.xml'
PORTAL, AID = 1387, 47900

# portais das hunts (posicoes escolhidas no jogo com o GM)
PORTAIS = {
	1: (115, 476, 11),
	2: (170, 481, 5),
	3: (302, 449, 7),
	4: (279, 416, 7),
	5: (213, 387, 9),
	6: (307, 338, 7),
	# hunts de level alto do Tibia atual (pracas livres de Rhyves)
	7: (177, 375, 7),
	8: (181, 381, 7),
	9: (193, 391, 7),
	10: (169, 364, 7),
	11: (166, 413, 7),
}

NPCS = {
	'Sacerdotisa Celeste': (157, 375, 7),
	'Alquimista Lia': (138, 397, 7),
	'Mago Teodoro': (167, 374, 7),
	'Armeiro Bruno': (140, 400, 7),
	'Guia Marina': (135, 399, 7),
}
TREINO = []  # sem bonecos de treino


def trocar_bloco(caminho, fim_tag, marcador, bloco):
	s = open(caminho, encoding='latin-1').read()
	for m in (marcador, 'FOLGARIA'):
		s = re.sub(r'\n?\t<!-- %s INICIO -->.*?<!-- %s FIM -->' % (m, m), '', s, flags=re.S)
	if bloco:
		i = s.rfind(fim_tag)
		s = s[:i].rstrip() + '\n\t<!-- %s INICIO -->\n' % marcador + bloco + '\n\t<!-- %s FIM -->\n' % marcador + s[i:]
	open(caminho, 'w', encoding='latin-1').write(s)


def main():
	# portais: so onde ainda nao tem
	adicionar = {}
	for n, (x, y, z) in PORTAIS.items():
		r = ler_regiao(MAPA, x, y, x, y, {z})
		if PORTAL in r[(x, y, z)]['itens']:
			continue
		adicionar[(x, y, z)] = [(PORTAL, {'aid': AID + n, 'desc': 'Portal da hunt %d (VIP).' % n})]
	feitos = editar_mapa(MAPA, adicionar, remover_blocos={(1024, 1024, 7)}, remover_towns={24})
	print('portais colocados agora:', feitos)

	linhas = []
	for nome, (x, y, z) in NPCS.items():
		linhas.append('\t<spawn centerx="%d" centery="%d" centerz="%d" radius="1">\n\t\t<npc name="%s" x="0" y="0" z="%d" spawntime="60" />\n\t</spawn>' % (x, y, z, nome, z))
	for x, y, z in TREINO:
		linhas.append('\t<spawn centerx="%d" centery="%d" centerz="%d" radius="1">\n\t\t<monster name="Boneco de Treino" x="0" y="0" z="%d" spawntime="10" />\n\t</spawn>' % (x, y, z, z))
	trocar_bloco(SPAWN, '</spawns>', 'VIP RHYVES', '\n'.join(linhas))
	trocar_bloco(CASAS, '</houses>', 'VIP RHYVES', '')
	print('spawns: %d NPCs e %d bonecos de treino; casas da Folgaria removidas' % (len(NPCS), len(TREINO)))


if __name__ == '__main__':
	main()
