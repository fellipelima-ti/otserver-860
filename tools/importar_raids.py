#!/usr/bin/env python3
"""
FolgaOt - traz as raids do Tibia (Canary: data-otservbr-global/raids) para data/raids/.

Uso (na pasta do servidor):  python3 tools/importar_raids.py <pasta do canary>

- Copia cada raid (formato XML do TFS: announce / singlespawn / areaspawn) so se todos os monstros dela existem no
  nosso servidor (data/monster e data/scripts/monsters) e se o lugar dela existe no nosso mapa (pelo menos um piso).
- Registra no data/raids/raids.xml entre os marcadores "RAIDS CANARY", com o mesmo intervalo do Canary
  (interval2 = minutos em media entre uma vez e outra; margin = minutos minimos depois do servidor ligar).
Pode rodar de novo: refaz o bloco.
"""
import os
import re
import shutil
import sys
import xml.etree.ElementTree as ET

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from consultar_tiles import ler_tiles  # noqa: E402

RAIDS = 'data/raids'
MAPA = 'data/world/forgotten.otbm'
# raids que o FolgaOt ja faz de outro jeito (Feroxa: lua cheia da Grimvale)
PULAR = {'feroxa'}
FATOR = 3


def monstros_do_servidor():
	nomes = set()
	for base in ('data/scripts/monsters', 'data/monster'):
		for raiz, _, arquivos in os.walk(base):
			for f in arquivos:
				t = open(os.path.join(raiz, f), encoding='latin-1').read()
				if f.endswith('.lua'):
					nomes |= {m.lower() for m in re.findall(r'createMonsterType\("([^"]+)"', t)}
				elif f.endswith('.xml'):
					m = re.search(r'<monster name="([^"]+)"', t)
					if m:
						nomes.add(m.group(1).lower())
	return nomes


def main():
	if len(sys.argv) < 2:
		print(__doc__)
		sys.exit(1)
	origem = os.path.join(sys.argv[1], 'data-otservbr-global', 'raids')
	lista = ET.parse(os.path.join(origem, 'raids.xml')).getroot()
	existem = monstros_do_servidor()
	raids, posicoes = [], {}
	for r in lista.iter('raid'):
		nome, arq = r.get('name'), r.get('file')
		if (nome or '').lower() in PULAR:
			continue
		caminho = os.path.join(origem, arq)
		if not os.path.exists(caminho):
			continue
		doc = ET.parse(caminho).getroot()
		mons = [e.get('name') for e in doc.iter('singlespawn')] + [m.get('name') for m in doc.iter('monster')]
		pos = [(int(e.get('x')), int(e.get('y')), int(e.get('z'))) for e in doc.iter('singlespawn')]
		for a in doc.iter('areaspawn'):
			if a.get('centerx'):
				pos.append((int(a.get('centerx')), int(a.get('centery')), int(a.get('centerz'))))
			elif a.get('fromx'):
				pos.append(((int(a.get('fromx')) + int(a.get('tox'))) // 2, (int(a.get('fromy')) + int(a.get('toy'))) // 2, int(a.get('fromz'))))
		raids.append((nome, arq, r.get('interval2') or '500', r.get('margin') or '60', mons, pos))
		posicoes[nome] = pos
	# o lugar existe no nosso mapa? (procura um piso num quadrado de 5 sqm em volta de cada ponto)
	pedir = set()
	for nome, pos in posicoes.items():
		for x, y, z in pos:
			pedir |= {(x + dx, y + dy, z) for dx in range(-2, 3) for dy in range(-2, 3)}
	tiles = ler_tiles(MAPA, pedir)
	feitas, sem_monstro, sem_lugar = [], [], []
	for nome, arq, intervalo, margem, mons, pos in raids:
		faltam = sorted({m for m in mons if m and m.lower() not in existem})
		if faltam:
			sem_monstro.append('%s (%s)' % (nome, ', '.join(faltam)))
			continue
		if pos and not all(any((x + dx, y + dy, z) in tiles for dx in range(-2, 3) for dy in range(-2, 3)) for x, y, z in pos):
			sem_lugar.append(nome)
			continue
		destino = os.path.join(RAIDS, arq)
		os.makedirs(os.path.dirname(destino), exist_ok=True)
		shutil.copyfile(os.path.join(origem, arq), destino)
		# FolgaOt: 3x o intervalo do Canary (com ~60 raids, sairia uma a cada ~8 min; assim ~25 min)
		feitas.append('\t<raid name="%s" file="%s" interval2="%d" margin="%s" />' % (nome.replace('"', ''), arq, int(intervalo) * FATOR, margem))
	arq = os.path.join(RAIDS, 'raids.xml')
	s = open(arq, encoding='utf-8').read()
	s = re.sub(r'\n?\t<!-- RAIDS CANARY INICIO[^>]*-->.*?<!-- RAIDS CANARY FIM -->\n?', '', s, flags=re.S)
	i = s.rfind('</raids>')
	s = s[:i].rstrip() + '\n\t<!-- RAIDS CANARY INICIO (tools/importar_raids.py) -->\n' + '\n'.join(feitas) + '\n\t<!-- RAIDS CANARY FIM -->\n' + s[i:]
	open(arq, 'w', encoding='utf-8').write(s)
	print('raids: %d; fora por monstro que nao temos: %d; fora por lugar que nao existe no mapa: %d' % (len(feitas), len(sem_monstro), len(sem_lugar)))
	for x in sem_monstro:
		print('  sem monstro:', x)
	if sem_lugar:
		print('  sem lugar:', ', '.join(sem_lugar))


if __name__ == '__main__':
	main()
