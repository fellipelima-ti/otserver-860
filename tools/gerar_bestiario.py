#!/usr/bin/env python3
"""
FolgaOt - gera os dados e as imagens da pagina "Monstros e loot" do site.

Uso (na pasta do servidor):
  python3 tools/gerar_bestiario.py <Tibia.dat> <Tibia.spr>
  python3 tools/gerar_bestiario.py <pasta data/things/1525>      (graficos do Tibia 15, tools/sprites15.py)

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
from desenhar_itens import Sprites, cor_tibia  # noqa: E402
from PIL import Image  # noqa: E402

MAX_QUADROS = 8      # quadros da animacao (andar / parado)
MS_POR_QUADRO = 150


def quadro_roupa(s, look, cores, quadro):
	"""Um quadro da aparencia, olhando para o sul, pintada com as cores do monstro."""
	w, h, layers, pxn, pyn, pzn, frames, ids = s.roupas[look]
	img = Image.new('RGBA', (32 * w, 32 * h), (0, 0, 0, 0))
	ax = 2 % pxn
	quadro %= frames
	for yy in range(h):
		for xx in range(w):
			def idx(layer):
				return ((((((quadro * pzn) + 0) * pyn + 0) * pxn + ax) * layers + layer) * h + yy) * w + xx
			base = s.sprite(ids[idx(0)])
			if layers > 1:
				bp, mp = base.load(), s.sprite(ids[idx(1)]).load()
				for y in range(32):
					for x in range(32):
						m = mp[x, y]
						k = {(255, 255, 0): 0, (255, 0, 0): 1, (0, 255, 0): 2, (0, 0, 255): 3}.get(m[:3]) if m[3] else None
						if k is not None:
							c, px = cor_tibia(cores[k]), bp[x, y]
							bp[x, y] = (px[0] * c[0] // 255, px[1] * c[1] // 255, px[2] * c[2] // 255, px[3])
			img.alpha_composite(base, (32 * (w - 1 - xx), 32 * (h - 1 - yy)))
	return img


def salvar_animacao(quadros, caminho_sem_ext, maximo=64):
	"""Grava GIF animado (ou PNG se for um quadro so), recortando igual em todos os quadros."""
	caixa = None
	for q in quadros:
		bb = q.getbbox()
		if bb:
			caixa = bb if caixa is None else (min(caixa[0], bb[0]), min(caixa[1], bb[1]), max(caixa[2], bb[2]), max(caixa[3], bb[3]))
	if caixa:
		quadros = [q.crop(caixa) for q in quadros]
	w, h = quadros[0].size
	if w > maximo or h > maximo:
		f = min(maximo / w, maximo / h)
		quadros = [q.resize((max(1, int(w * f)), max(1, int(h * f))), Image.LANCZOS) for q in quadros]
	if len(quadros) == 1:
		quadros[0].save(caminho_sem_ext + '.png', optimize=True)
		return '.png'
	pal = []
	for q in quadros:
		a = q.getchannel('A').point(lambda v: 255 if v >= 128 else 0)
		p = q.convert('RGB').quantize(255, dither=Image.Dither.NONE)
		p.paste(255, mask=a.point(lambda v: 255 - v))
		p.info['transparency'] = 255
		pal.append(p)
	pal[0].save(caminho_sem_ext + '.gif', save_all=True, append_images=pal[1:], duration=MS_POR_QUADRO,
		loop=0, disposal=2, transparency=255, optimize=False)
	return '.gif'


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
	if len(sys.argv) < 2 or (len(sys.argv) < 3 and not os.path.isdir(sys.argv[1])):
		print(__doc__)
		sys.exit(1)
	if os.path.isdir(sys.argv[1]):
		from sprites15 import Sprites15
		s = Sprites15(sys.argv[1])
	else:
		s = Sprites(sys.argv[1], sys.argv[2])
	graficos15 = os.path.isdir(sys.argv[1])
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
		ext = ''
		try:
			if lk.get('t') and lk['t'] in s.roupas:
				cores = (lk['h'], lk['b'], lk['l'], lk['f'])
				if graficos15:
					img = [s.quadro(lk['t'], cores, q) for q in range(min(s.quadros(lk['t']), MAX_QUADROS))]
				else:
					frames = s.roupas[lk['t']][6]
					# 3 quadros (aparencias antigas): parado + 2 passos -> anda alternando os passos
					seq = [1, 0, 2, 0] if frames == 3 else list(range(min(frames, MAX_QUADROS)))
					img = [quadro_roupa(s, lk['t'], cores, q) for q in seq]
			elif lk.get('ex'):
				img = [s.item(lk['ex'])]
		except Exception:
			img = None
		if img is not None:
			for velho in glob.glob('%s/img/m/%s.*' % (SAIDA, slug)):
				os.remove(velho)
			ext = salvar_animacao(img, '%s/img/m/%s' % (SAIDA, slug))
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
			'b': 1 if chave in bosses else 0, 'i': (slug + ext) if img is not None else '', 'l': loot})

	with open(SAIDA + '/dados.js', 'w', encoding='utf-8') as f:
		f.write('window.FOLGA_BESTIARIO = ')
		json.dump(dados, f, ensure_ascii=False, separators=(',', ':'))
		f.write(';\n')
	print('monstros: %d (sem imagem: %d); imagens de itens: %d' % (len(dados), sem_imagem, len(itens_feitos)))


if __name__ == '__main__':
	main()
