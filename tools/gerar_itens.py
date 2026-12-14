#!/usr/bin/env python3
"""
FolgaOt - gera os dados e as imagens da pagina "Itens" do site.

Uso (na pasta do servidor):
  python3 tools/gerar_itens.py <Tibia.dat> <Tibia.spr>
  python3 tools/gerar_itens.py <pasta data/things/1525>      (graficos do Tibia 15, tools/sprites15.py)

Le todos os equipamentos do servidor (data/items/items.xml: slotType e weaponType), com ataque, defesa, armadura,
alcance, bonus de skill, protecoes e o level/vocacao para usar (data/movements/movements.xml, data/weapons/weapons.xml
e os scripts dos itens novos do Tibia atual). Junta quem dropa cada item (site/bestiario/dados.js) e quanto o
Mercador de Loot paga (data/lib/core/helblazer_precos_loot.lua). Desenha cada item com as sprites do cliente.
Grava em site/itens/ (dados.js + img/). O instalar-site.sh copia para o site.
"""
import glob
import json
import os
import re
import sys

sys.path.insert(0, __file__.rsplit('/', 1)[0])
from desenhar_itens import Sprites  # noqa: E402

SAIDA = 'site/itens'

# categoria: (chave, nome)
CATEGORIAS = [
	('capacete', 'Capacetes'), ('armadura', 'Armaduras'), ('calca', 'Calças'), ('bota', 'Botas'),
	('escudo', 'Escudos'), ('espada', 'Espadas'), ('machado', 'Machados'), ('clava', 'Clavas'),
	('distancia', 'Distância'), ('municao', 'Munição'), ('varinha', 'Varinhas e cajados'),
	('amuleto', 'Amuletos'), ('anel', 'Anéis'), ('mochila', 'Mochilas'),
]
VOCS = {'sorcerer': 'sorcerer', 'master sorcerer': 'sorcerer', 'druid': 'druid', 'elder druid': 'druid',
	'paladin': 'paladin', 'royal paladin': 'paladin', 'knight': 'knight', 'elite knight': 'knight'}
ELEM = {'fire': 'fogo', 'ice': 'gelo', 'energy': 'energia', 'earth': 'terra', 'poison': 'terra', 'holy': 'sagrado',
	'death': 'morte', 'physical': 'físico', 'drown': 'afogamento', 'lifedrain': 'roubo de vida', 'manadrain': 'roubo de mana'}
SKILLS = {'skillsword': 'espada', 'skillaxe': 'machado', 'skillclub': 'clava', 'skilldist': 'distância',
	'skillshield': 'escudo', 'skillfist': 'punho', 'magiclevelpoints': 'magic level', 'magicpoints': 'magic level'}


def categoria(a):
	wt = a.get('weapontype', '').lower()
	st = a.get('slottype', '').lower()
	if wt == 'sword':
		return 'espada'
	if wt == 'axe':
		return 'machado'
	if wt == 'club':
		return 'clava'
	if wt == 'distance':
		return 'distancia'
	if wt in ('ammunition',) or st == 'ammo':
		return 'municao'
	if wt == 'wand':
		return 'varinha'
	if wt == 'shield':
		return 'escudo'
	return {'head': 'capacete', 'body': 'armadura', 'legs': 'calca', 'feet': 'bota', 'necklace': 'amuleto',
		'ring': 'anel', 'backpack': 'mochila'}.get(st)


def ler_itens():
	x = open('data/items/items.xml', encoding='latin-1').read()
	itens = {}
	for m in re.finditer(r'<item id="(\d+)"([^>]*?)(/>|>(.*?)</item>)', x, re.S):
		cab = m.group(2)
		nome = re.search(r'name="([^"]*)"', cab)
		if not nome or not m.group(4):
			continue
		a = {k.lower(): v for k, v in re.findall(r'key="(\w+)" value="([^"]*)"', m.group(4))}
		cat = categoria(a)
		if not cat:
			continue
		itens[int(m.group(1))] = {'nome': nome.group(1), 'cat': cat, 'a': a}
	return itens


def requisitos():
	"""{id: (level, set de vocacoes base)}"""
	req = {}

	def juntar(i, level, vocs):
		l0, v0 = req.get(i, (0, set()))
		req[i] = (max(l0, level), v0 | vocs)

	t = open('data/movements/movements.xml', encoding='latin-1').read()
	for m in re.finditer(r'<movevent event="Equip"([^>]*?)(/>|>(.*?)</movevent>)', t, re.S):
		cab = m.group(1)
		ids = []
		um = re.search(r'itemid="(\d+)"', cab)
		de = re.search(r'fromid="(\d+)" toid="(\d+)"', cab)
		if um:
			ids = [int(um.group(1))]
		elif de:
			ids = list(range(int(de.group(1)), int(de.group(2)) + 1))
		lv = re.search(r'level="(\d+)"', cab)
		vocs = {VOCS[v.lower()] for v in re.findall(r'<vocation name="([^"]+)"', m.group(3) or '') if v.lower() in VOCS}
		for i in ids:
			juntar(i, int(lv.group(1)) if lv else 0, vocs)
	t = open('data/weapons/weapons.xml', encoding='latin-1').read()
	for m in re.finditer(r'<(?:wand|melee|distance) id="(\d+)"([^>]*?)(/>|>(.*?)</(?:wand|melee|distance)>)', t, re.S):
		lv = re.search(r'level="(\d+)"', m.group(2))
		vocs = {VOCS[v.lower()] for v in re.findall(r'<vocation name="([^"]+)"', m.group(4) or '') if v.lower() in VOCS}
		juntar(int(m.group(1)), int(lv.group(1)) if lv else 0, vocs)
	novos = open('data/scripts/movements/folgaot_itens_novos.lua', encoding='latin-1').read()
	if os.path.exists('data/scripts/movements/folgaot_itens_tibia15.lua'):
		novos += open('data/scripts/movements/folgaot_itens_tibia15.lua', encoding='latin-1').read()
	for m in re.finditer(r'registrar\("equip", "\w+", (\d+), \{([^}]*)\}, \{([^}]*)\}\)', novos):
		vocs = {VOCS[v.lower()] for v in re.findall(r'"([^"]+)"', m.group(2)) if v.lower() in VOCS}
		for i in re.findall(r'\d+', m.group(3)):
			juntar(int(i), int(m.group(1)), vocs)
	var = open('data/scripts/weapons/folgaot_varinhas_novas.lua', encoding='latin-1').read()
	if os.path.exists('data/scripts/weapons/folgaot_varinhas_tibia15.lua'):
		var += open('data/scripts/weapons/folgaot_varinhas_tibia15.lua', encoding='latin-1').read()
	for m in re.finditer(r'varinha\((\d+), (\d+), \d+, \d+, \d+, "\w*", \{([^}]*)\}\)', var):
		vocs = {VOCS[v.lower()] for v in re.findall(r'"([^"]+)"', m.group(3)) if v.lower() in VOCS}
		juntar(int(m.group(1)), int(m.group(2)), vocs)
	return req


def danos_varinhas():
	"""{id: (min, max, elemento)} das varinhas."""
	d = {}
	t = open('data/weapons/weapons.xml', encoding='latin-1').read()
	for m in re.finditer(r'<wand id="(\d+)"[^>]*?min="(\d+)" max="(\d+)" type="(\w+)"', t):
		d[int(m.group(1))] = (int(m.group(2)), int(m.group(3)), m.group(4))
	var = open('data/scripts/weapons/folgaot_varinhas_novas.lua', encoding='latin-1').read()
	if os.path.exists('data/scripts/weapons/folgaot_varinhas_tibia15.lua'):
		var += open('data/scripts/weapons/folgaot_varinhas_tibia15.lua', encoding='latin-1').read()
	for m in re.finditer(r'varinha\((\d+), \d+, \d+, (\d+), (\d+), "(\w*)"', var):
		d[int(m.group(1))] = (int(m.group(2)), int(m.group(3)), m.group(4))
	return d


def drops():
	"""{nome do item (minusculo): [(monstro, chance)]}"""
	por = {}
	try:
		d = json.loads(open('site/bestiario/dados.js', encoding='utf-8').read().split('=', 1)[1].rstrip().rstrip(';'))
	except (OSError, ValueError):
		return por
	for mon in d:
		for it in mon['l']:
			por.setdefault(it[0].lower(), []).append((mon['n'], it[2], mon.get('b', 0)))
	return por


def precos():
	p = {}
	try:
		for m in re.finditer(r'\[(\d+)\] = (\d+)', open('data/lib/core/helblazer_precos_loot.lua', encoding='latin-1').read()):
			p[int(m.group(1))] = int(m.group(2))
	except OSError:
		pass
	return p


def num(a, k):
	try:
		return int(a.get(k, 0))
	except ValueError:
		return 0


def main():
	if len(sys.argv) < 2 or (len(sys.argv) < 3 and not os.path.isdir(sys.argv[1])):
		print(__doc__)
		sys.exit(1)
	if os.path.isdir(sys.argv[1]):
		from sprites15 import Sprites15
		s = Sprites15(sys.argv[1])
	else:
		s = Sprites(sys.argv[1], sys.argv[2])
	os.makedirs(SAIDA + '/img', exist_ok=True)
	for f in glob.glob(SAIDA + '/img/*'):
		os.remove(f)
	itens, req, var, dr, pr = ler_itens(), requisitos(), danos_varinhas(), drops(), precos()
	dados, vistos = [], set()
	for i in sorted(itens):
		it = itens[i]
		nome = it['nome']
		chave = (nome.lower(), it['cat'])
		if chave in vistos or not nome.strip():
			continue  # mesmo item em outro estado (ex.: anel ligado) ou repetido
		im = s.item(i)
		if im.getpixel((0, 0))[:3] == (255, 0, 255) or not im.getbbox():
			continue  # sem desenho no cliente
		vistos.add(chave)
		a = it['a']
		d = {'n': nome, 'c': it['cat'], 'i': i}
		for k, curto in (('attack', 'at'), ('defense', 'df'), ('extradef', 'ed'), ('armor', 'ar'), ('range', 'al'),
				('hitchance', 'hc'), ('containersize', 'cs'), ('speed', 'vl')):
			if num(a, k):
				d[curto] = num(a, k)
		if num(a, 'weight'):
			d['p'] = round(num(a, 'weight') / 100, 2)
		el = [(ELEM[k[7:]], num(a, k)) for k in a if k.startswith('element') and k[7:] in ELEM and num(a, k)]
		if el:
			d['el'] = el
		ab = [(ELEM.get(k[13:], k[13:]), num(a, k)) for k in a if k.startswith('absorbpercent') and num(a, k)]
		if ab:
			d['pr'] = ab
		sk = [(SKILLS[k], num(a, k)) for k in a if k in SKILLS and num(a, k)]
		if sk:
			d['sk'] = sk
		if i in var:
			mn, mx, e = var[i]
			d['va'] = [mn, mx, ELEM.get(e, e)]
		if a.get('slottype', '').lower() == 'two-handed':
			d['dm'] = 1
		lv, vocs = req.get(i, (0, set()))
		if lv:
			d['l'] = lv
		if vocs:
			d['v'] = sorted(vocs)
		if i in pr:
			d['$'] = pr[i]
		quem = sorted(dr.get(nome.lower(), []), key=lambda x: -x[1])
		if quem:
			d['dr'] = [[q[0], q[1], q[2]] for q in quem[:12]]
			d['nd'] = len(quem)
		im.save('%s/img/%d.png' % (SAIDA, i), optimize=True)
		dados.append(d)
	with open(SAIDA + '/dados.js', 'w', encoding='utf-8') as f:
		f.write('window.FOLGA_ITENS_CATS = ')
		json.dump(CATEGORIAS, f, ensure_ascii=False)
		f.write(';\nwindow.FOLGA_ITENS = ')
		json.dump(dados, f, ensure_ascii=False, separators=(',', ':'))
		f.write(';\n')
	from collections import Counter
	c = Counter(d['c'] for d in dados)
	print('%d itens: %s' % (len(dados), ', '.join('%s %d' % (k, c[k]) for k, _ in CATEGORIAS)))


if __name__ == '__main__':
	main()
