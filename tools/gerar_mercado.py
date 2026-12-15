#!/usr/bin/env python3
"""
FolgaOt - nomes e imagens dos itens para a pagina "Mercado" do site.

Uso (na pasta do servidor):
  python3 tools/gerar_mercado.py <pasta data/things/1525>      (graficos do Tibia 15, tools/sprites15.py)

Le todos os itens que podem ser pegos (flag pickupable do items.otb) com nome no items.xml e desenha os que ainda
nao tem imagem na pagina Itens (site/itens/img). Grava em site/mercado/ (nomes.js + img/). O instalar-site.sh
copia para o site. A pagina le as ofertas direto do banco (tabela player_shop_items, a mesma do Mercado do jogo).
"""
import glob
import json
import os
import re
import struct
import sys

sys.path.insert(0, __file__.rsplit('/', 1)[0])

SAIDA = 'site/mercado'
PICKUPABLE = 1 << 5


def otb_pegaveis(caminho='data/items/items.otb'):
	d = open(caminho, 'rb').read()
	ESC, START, END = 0xFD, 0xFE, 0xFF

	def props(p):
		o = bytearray()
		while True:
			b = d[p]
			if b == ESC:
				o.append(d[p + 1]); p += 2
			elif b in (START, END):
				return bytes(o), p
			else:
				o.append(b); p += 1

	p = 6
	_, p = props(p)
	out = set()
	while d[p] == START:
		p += 2
		pr, p = props(p)
		while d[p] == START:
			prof = 0
			while True:
				b = d[p]
				if b == ESC:
					p += 2; continue
				if b == START:
					prof += 1
				elif b == END:
					prof -= 1
					if prof == 0:
						p += 1; break
				p += 1
		p += 1
		flags = struct.unpack('<I', pr[0:4])[0]
		i = 4
		while i < len(pr):
			a = pr[i]
			ln = struct.unpack('<H', pr[i + 1:i + 3])[0]
			if a == 0x10 and flags & PICKUPABLE:
				out.add(struct.unpack('<H', pr[i + 3:i + 5])[0])
			i += 3 + ln
	return out


def nomes():
	x = open('data/items/items.xml', encoding='latin-1').read()
	out = {}
	for m in re.finditer(r'<item\s+([^>]*?)/?>', x):
		a = dict(re.findall(r'(\w+)="([^"]*)"', m.group(1)))
		if not a.get('name', '').strip():
			continue
		if 'id' in a:
			ids = [int(a['id'])]
		elif 'fromid' in a and 'toid' in a:
			ids = range(int(a['fromid']), int(a['toid']) + 1)
		else:
			continue
		for i in ids:
			out[i] = a['name'].encode('latin-1').decode('utf-8', 'replace') if any(ord(c) > 127 for c in a['name']) else a['name']
	return out


def main():
	if len(sys.argv) < 2 or not os.path.isdir(sys.argv[1]):
		print(__doc__)
		sys.exit(1)
	from sprites15 import Sprites15
	s = Sprites15(sys.argv[1])
	os.makedirs(SAIDA + '/img', exist_ok=True)
	for f in glob.glob(SAIDA + '/img/*'):
		os.remove(f)
	ja = {int(os.path.basename(f)[:-4]) for f in glob.glob('site/itens/img/*.png')}
	peg, nm = otb_pegaveis(), nomes()
	dados, novos = {}, 0
	for i in sorted(peg):
		if i not in nm:
			continue
		if i in ja:
			dados[i] = [nm[i], 1]  # imagem em folgaot-itens/img
			continue
		try:
			im = s.item(i)
		except Exception:
			im = None
		if im is None or not im.getbbox() or im.getpixel((0, 0))[:3] == (255, 0, 255):
			dados[i] = [nm[i], 0]
			continue
		im.save('%s/img/%d.png' % (SAIDA, i), optimize=True)
		dados[i] = [nm[i], 2]  # imagem em folgaot-mercado/img
		novos += 1
	with open(SAIDA + '/nomes.js', 'w', encoding='utf-8') as f:
		f.write('window.FOLGA_MERCADO_ITENS = ')
		json.dump(dados, f, ensure_ascii=False, separators=(',', ':'))
		f.write(';\n')
	print('%d itens (%d imagens novas, %d da pagina Itens)' % (len(dados), novos, sum(1 for v in dados.values() if v[1] == 1)))


if __name__ == '__main__':
	main()
