#!/usr/bin/env python3
"""
FolgaOt - gera os dados e as imagens da pagina "Monstros e loot" do site.

Uso (na pasta do servidor):
  python3 tools/gerar_bestiario.py <Tibia.dat> <Tibia.spr>

Le todos os monstros do servidor (data/monster/*.xml e data/scripts/monsters/**.lua), o loot de cada um
e quantas vezes ele nasce no mapa, desenha o monstro e cada item com as sprites do nosso cliente e grava em
site/bestiario/ (dados.js + img/). O instalar-site.sh copia para o site.
"""
import glob
import json
import os
import re
import sys
import xml.etree.ElementTree as ET
from collections import Counter

sys.path.insert(0, __file__.rsplit('/', 1)[0])
from desenhar_itens import Sprites, roupa_colorida  # noqa: E402

SAIDA = 'site/bestiario'


def nomes_itens():
	por_id, por_nome = {}, {}
	xml = open('data/items/items.xml', encoding='latin-1').read()
	for m in re.finditer(r'<item (?:id="(\d+)"|fromid="(\d+)" toid="(\d+)")[^>]*?name="([^"]*)"', xml):
		a = int(m.group(1) or m.group(2))
		b = int(m.group(1) or m.group(3))
		for i in range(a, b + 1):
			por_id.setdefault(i, m.group(4))
			por_nome.setdefault(m.group(4).lower(), i)
	return por_id, por_nome


def num(t, chave, padrao=0):
	m = re.search(r'\b%s\s*=\s*(-?\d+)' % chave, t)
	return int(m.group(1)) if m else padrao


def ler_monstros(por_nome):
	mons = {}

	def resolver(ident):
		if ident is None:
			return None
		if str(ident).isdigit():
			return int(ident)
		return por_nome.get(str(ident).lower())

	idx = open('data/monster/monsters.xml', encoding='latin-1').read()
	for nome, arq in re.findall(r'<monster name="([^"]+)" file="([^"]+)"', idx):
		f = 'data/monster/' + arq
		if not os.path.exists(f):
			continue
		x = re.sub(r'<\?xml[^>]*\?>', '', open(f, encoding='latin-1', errors='ignore').read())
		try:
			r = ET.fromstring(x)
		except ET.ParseError:
			continue
		hp = r.find('health')
		look = r.find('look')
		loot = []

		def loot_xml(el):
			for it in el.findall('item'):
				sid = resolver(it.get('id') or it.get('name'))
				ch = int(it.get('chance') or it.get('chance1') or 100000)
				loot.append((sid, ch, int(it.get('countmax') or 1)))
				ins = it.find('inside')
				if ins is not None:
					loot_xml(ins)
		if r.find('loot') is not None:
			loot_xml(r.find('loot'))
		mons[nome.lower()] = dict(
			nome=nome, vida=int(hp.get('max')) if hp is not None else 0, exp=int(r.get('experience') or 0),
			look=dict(t=int(look.get('type') or 0), h=int(look.get('head') or 0), b=int(look.get('body') or 0),
				l=int(look.get('legs') or 0), f=int(look.get('feet') or 0), ex=int(look.get('typeex') or 0)) if look is not None else {},
			loot=loot)

	for f in glob.glob('data/scripts/monsters/**/*.lua', recursive=True):
		x = open(f, encoding='latin-1', errors='ignore').read()
		m = re.search(r'createMonsterType\("([^"]+)"', x)
		if not m:
			continue
		o = re.search(r'monster\.outfit\s*=\s*\{(.*?)\}', x, re.S)
		ot = o.group(1) if o else ''
		loot = []
		bl = re.search(r'monster\.loot\s*=\s*\{(.*?)\n\}[ \t]*\n', x, re.S)
		if bl:
			for e in re.finditer(r'\{([^{}]*?\bchance\s*=\s*\d+[^{}]*?)\}', bl.group(1)):
				t = e.group(1)
				i = re.search(r'\b(?:id|name)\s*=\s*("([^"]*)"|\d+)', t)
				ident = (i.group(2) if i and i.group(2) is not None else (i.group(1) if i else None))
				loot.append((resolver(ident), num(t, 'chance'), num(t, 'maxCount', 1) or 1))
		mons[m.group(1).lower()] = dict(
			nome=m.group(1), vida=num(x, r'monster\.maxHealth') or num(x, r'monster\.health'), exp=num(x, r'monster\.experience'),
			look=dict(t=num(ot, 'lookType'), h=num(ot, 'lookHead'), b=num(ot, 'lookBody'), l=num(ot, 'lookLegs'),
				f=num(ot, 'lookFeet'), ex=num(ot, 'lookTypeEx')),
			loot=loot)
	return mons


def recortar(img, maximo=64):
	bb = img.getbbox()
	if bb:
		img = img.crop(bb)
	if img.width > maximo or img.height > maximo:
		img.thumbnail((maximo, maximo))
	return img


def main():
	if len(sys.argv) < 3:
		print(__doc__)
		sys.exit(1)
	s = Sprites(sys.argv[1], sys.argv[2])
	por_id, por_nome = nomes_itens()
	mons = ler_monstros(por_nome)

	spawns = Counter()
	for sp in ET.parse('data/world/forgotten-spawn.xml').getroot().iter('spawn'):
		for c in sp:
			if c.tag == 'monster':
				spawns[(c.get('name') or '').lower()] += 1
	bosses = set(n.lower() for n in re.findall(r'nome = "([^"]+)"', open('data/scripts/helblazer/bosses.lua', encoding='latin-1').read()))

	os.makedirs(SAIDA + '/img/m', exist_ok=True)
	os.makedirs(SAIDA + '/img/i', exist_ok=True)
	itens_feitos = set(os.path.basename(p)[:-4] for p in glob.glob(SAIDA + '/img/i/*.png'))
	dados, sem_imagem = [], 0
	for chave, m in sorted(mons.items()):
		lk = m['look']
		slug = re.sub(r'[^a-z0-9]+', '-', chave).strip('-')
		img = None
		try:
			if lk.get('t') and lk['t'] in s.roupas:
				img = roupa_colorida(s, lk['t'], (lk['h'], lk['b'], lk['l'], lk['f']))
			elif lk.get('ex'):
				img = s.item(lk['ex'])
		except Exception:
			img = None
		if img is not None:
			recortar(img).save('%s/img/m/%s.png' % (SAIDA, slug), optimize=True)
		else:
			sem_imagem += 1
		loot = []
		for sid, ch, qtd in sorted(m['loot'], key=lambda l: -l[1]):
			if not sid or sid not in por_id:
				continue
			if str(sid) not in itens_feitos:
				(lambda im: im.crop((im.width - 32, im.height - 32, im.width, im.height)))(s.item(sid)).save('%s/img/i/%d.png' % (SAIDA, sid), optimize=True)
				itens_feitos.add(str(sid))
			loot.append([por_id[sid], sid, round(ch / 1000, 3), qtd])
		dados.append({'n': m['nome'], 'v': m['vida'], 'e': m['exp'], 's': spawns[chave],
			'b': 1 if chave in bosses else 0, 'i': slug if img is not None else '', 'l': loot})

	with open(SAIDA + '/dados.js', 'w', encoding='utf-8') as f:
		f.write('window.FOLGA_BESTIARIO = ')
		json.dump(dados, f, ensure_ascii=False, separators=(',', ':'))
		f.write(';\n')
	print('monstros: %d (sem imagem: %d); imagens de itens: %d' % (len(dados), sem_imagem, len(itens_feitos)))


if __name__ == '__main__':
	main()
