#!/usr/bin/env python3
"""
FolgaOt - tempo dos corpos dos monstros igual ao do Tibia atual.

Uso: python3 tools/corpos_tibia.py <items.xml do Canary> [aplicar] [--porcento N]

Para cada corpo usado por um monstro (data/monster), pega a sequencia de etapas do Canary (ids do cliente, igual ao
Tibia: ex. 10 s fresco, 5 min, 5 min, 1 min e some) e escreve no nosso data/items/items.xml as mesmas etapas com
os nossos ids (ponte pelo client id do items.otb): "duration" e "decayTo" de cada etapa.
Sem "aplicar" so mostra o que mudaria. Pode rodar de novo.
--porcento N: cada etapa dura N% da do Tibia (minimo 30 s; o corpo fresco, 10 s no Tibia, fica 5 s). O FolgaOt usa 30:
cerca de 3 minutos no total (5 s, 1 min 30 s, 1 min 30 s, 30 s) em vez dos 11 do Tibia.
"""
import glob
import os
import re
import sys
import xml.etree.ElementTree as ET

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from tabela_traducao import ler_otb  # noqa: E402

ITEMS = 'data/items/items.xml'


def carregar(caminho):
	it = {}
	for e in ET.parse(caminho).getroot().iter('item'):
		if e.get('id'):
			ids = [int(e.get('id'))]
		elif e.get('fromid'):
			ids = range(int(e.get('fromid')), int(e.get('toid')) + 1)
		else:
			continue
		at = {a.get('key'): a.get('value') for a in e.findall('attribute')}
		for i in ids:
			it[i] = ((e.get('name') or '').lower(), at, bool(e.get('fromid')))
	return it


def cadeia(it, c):
	etapas = []
	while c and c in it and c not in [x[0] for x in etapas]:
		nome, at, _ = it[c]
		prox = int(at.get('decayTo', 0) or 0)
		etapas.append((c, int(at.get('duration', 0) or 0), prox))
		c = prox
	return etapas


def corpos_dos_monstros():
	corpos = set()
	for f in glob.glob('data/monster/**/*.xml', recursive=True):
		for m in re.finditer(r'corpse="(\d+)"', open(f, errors='ignore').read()):
			corpos.add(int(m.group(1)))
	for f in glob.glob('data/monster/**/*.lua', recursive=True) + glob.glob('data/scripts/monsters/**/*.lua', recursive=True):
		for m in re.finditer(r'corpse\s*=\s*(\d+)', open(f, errors='ignore').read()):
			corpos.add(int(m.group(1)))
	corpos.discard(0)
	return corpos


PORCENTO = int(sys.argv[sys.argv.index('--porcento') + 1]) if '--porcento' in sys.argv else 100


def tempo(d):
	"""duracao de uma etapa com o --porcento"""
	if PORCENTO == 100 or not d:
		return d
	if d <= 10:
		return 5
	return max(30, d * PORCENTO // 100)


def main():
	if len(sys.argv) < 2:
		print(__doc__)
		sys.exit(1)
	nos = carregar(ITEMS)
	can = carregar(sys.argv[1])
	otb = ler_otb('data/items/items.otb')
	s2c = {s: c for s, (g, c) in otb.items()}
	c2s = {}
	for s, (g, c) in sorted(otb.items()):
		c2s.setdefault(c, []).append(s)

	def servidor(cid, nome):
		ops = [s for s in c2s.get(cid, []) if s in nos]
		for s in ops:
			if nos[s][0] == nome:
				return s
		return ops[0] if ops else None

	novo = {}  # server id -> (duration, decayTo)
	pulados = []
	for corpo in sorted(corpos_dos_monstros()):
		if corpo not in nos or corpo not in s2c:
			continue
		etapas = cadeia(can, s2c[corpo])
		if not etapas or not any(d for _, d, _ in etapas):
			continue  # no Tibia esse corpo tambem nao some (o servidor tira depois de 10 min)
		ids = [corpo] + [servidor(c, can[c][0]) for c, _, _ in etapas[1:]]
		if None in ids:
			pulados.append(corpo)
			continue
		for i, (c, d, prox) in enumerate(etapas):
			d = tempo(d)
			s = ids[i]
			seguinte = ids[i + 1] if i + 1 < len(ids) else 0
			if nos[s][2] or nos[s][1].get('type') == 'magicfield':
				pulados.append(s)  # faixa (fromid/toid) ou campo de magia (o poison gas tambem e campo de runa)
				continue
			valor = (d, seguinte)
			if s in novo and novo[s] != valor:
				continue  # item ja usado por outra sequencia: mantem a primeira
			novo[s] = valor

	mudar = {s: v for s, v in novo.items() if (int(nos[s][1].get('duration', 0) or 0), int(nos[s][1].get('decayTo', 0) or 0)) != v}
	print('etapas de corpos para ajustar: %d (de %d); sem equivalente no nosso items.otb: %d' % (len(mudar), len(novo), len(pulados)))
	for s in list(mudar)[:15]:
		at = nos[s][1]
		print('  %d %s: %s/%s -> %s/%s' % (s, nos[s][0], at.get('duration'), at.get('decayTo'), mudar[s][0], mudar[s][1]))
	if len(sys.argv) < 3 or sys.argv[2] != 'aplicar':
		return

	texto = open(ITEMS, encoding='utf-8').read()

	def troca(m):
		s = int(m.group(2))
		if s not in mudar:
			return m.group(0)
		d, prox = mudar[s]
		bloco = m.group(0)
		bloco = re.sub(r'\s*<attribute key="(duration|decayTo)" value="[^"]*"\s*/>', '', bloco)
		attrs = '\n\t\t<attribute key="decayTo" value="%d" />' % prox
		if d:
			attrs += '\n\t\t<attribute key="duration" value="%d" />' % d
		if bloco.endswith('/>') and '</item>' not in bloco:
			return bloco[:-2].rstrip() + '>' + attrs + '\n\t</item>'
		return re.sub(r'\s*</item>$', attrs + '\n\t</item>', bloco)

	texto2, n = re.subn(r'<item (?:[^>]*? )?id="()(\d+)"[^>]*?(?:/>|>.*?</item>)', troca, texto, flags=re.S)
	open(ITEMS, 'w', encoding='utf-8').write(texto2)
	print('items.xml atualizado')


if __name__ == '__main__':
	main()
