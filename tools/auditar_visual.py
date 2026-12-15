#!/usr/bin/env python3
"""
FolgaOt - procura defeitos VISUAIS no mapa (data/world/forgotten.otbm), bloco por bloco (pouca memoria).

  - sem chao: piso com itens mas sem chao (o item fica "flutuando" e parece uma sombra);
  - sem desenho: item que o cliente com os graficos do Tibia 15 nao desenha (fica invisivel ou como mancha);
  - agua: piso de agua com coisa que nao e de agua em cima (chao de terra/grama por cima da agua, parede, arvore).
Grava o resumo em docs/auditoria_visual.md e a lista completa em JSON (--json saida.json).

Uso: python3 tools/auditar_visual.py <pasta dos graficos do Tibia 15 (assets)> [--json saida.json]
"""
import json
import struct
import sys
from collections import defaultdict

sys.path.insert(0, __file__.rsplit('/', 1)[0])
from consultar_tiles import _props, _pular, _itens_do_no, START  # noqa: E402
from tabela_traducao import ler_otb  # noqa: E402

MAPA = 'data/world/forgotten.otbm'
GRUPO_GROUND = 1


def flags_otb(caminho='data/items/items.otb'):
	"""{server id: flags} lendo o items.otb (para saber o que bloqueia)."""
	d = open(caminho, 'rb').read()
	out = {}
	p = 6
	_, p = _props(d, p)
	while d[p] == START:
		p += 2
		pr, p = _props(d, p)
		while d[p] == START:
			p = _pular(d, p)
		p += 1
		fl = struct.unpack('<I', pr[0:4])[0]
		i = 4
		while i < len(pr):
			a = pr[i]
			ln = struct.unpack('<H', pr[i + 1:i + 3])[0]
			if a == 0x10:
				out[struct.unpack('<H', pr[i + 3:i + 5])[0]] = fl
			i += 3 + ln
	return out


def percorrer(caminho):
	"""gera (x, y, z, [ids]) de todos os pisos."""
	d = open(caminho, 'rb').read()
	p = 4 + 2
	_, p = _props(d, p)
	p += 2
	_, p = _props(d, p)
	while d[p] == START:
		if d[p + 1] != 4:
			p = _pular(d, p)
			continue
		p += 2
		pr, p = _props(d, p)
		bx, by, bz = struct.unpack('<HHB', pr[:5])
		while d[p] == START:
			ttipo = d[p + 1]
			p += 2
			pr, p = _props(d, p)
			x, y = bx + pr[0], by + pr[1]
			ids = []
			i = 2 + (4 if ttipo == 14 else 0)
			while i < len(pr):
				a = pr[i]
				i += 1
				if a == 3:
					i += 4
				elif a == 9:
					ids.append(struct.unpack('<H', pr[i:i + 2])[0])
					i += 2
				else:
					break
			while d[p] == START:
				if d[p + 1] == 6:
					p = _itens_do_no(d, p, ids)
				else:
					p = _pular(d, p)
			p += 1
			yield x, y, bz, ids
		p += 1


def main():
	args = [a for a in sys.argv[1:] if not a.startswith('--')]
	if not args:
		print(__doc__)
		sys.exit(1)
	from sprites15 import Sprites15
	s15 = Sprites15(args[0])
	desenhaveis = set(s15.objs)
	otb = ler_otb('data/items/items.otb')
	fl = flags_otb()
	nomes = {}
	import re
	for m in re.finditer(r'<item id="(\d+)"[^>]*name="([^"]*)"', open('data/items/items.xml', encoding='latin-1').read()):
		nomes[int(m.group(1))] = m.group(2)
	agua = {i for i, n in nomes.items() if n in ('water', 'shallow water', 'sea water', 'swamp water', 'deep water')}
	achados = defaultdict(list)
	total = 0
	for x, y, z, ids in percorrer(MAPA):
		total += 1
		if not ids:
			continue
		g0 = otb.get(ids[0], (0, 0))[0]
		if g0 != GRUPO_GROUND:
			achados['sem chao'].append((x, y, z, ids[0]))
		for i in ids:
			cid = otb.get(i, (0, 0))[1]
			if cid and cid not in desenhaveis:
				achados['sem desenho'].append((x, y, z, i))
		if ids[0] in agua:
			for i in ids[1:]:
				if otb.get(i, (0, 0))[0] == GRUPO_GROUND or (fl.get(i, 0) & 1 and i not in agua):
					achados['agua'].append((x, y, z, i))
					break
	print('%d pisos lidos' % total)
	linhas = ['# Auditoria visual do mapa', '', 'Gerado por tools/auditar_visual.py.', '']
	for tipo, lista in achados.items():
		por_item = defaultdict(int)
		for *_, i in lista:
			por_item[i] += 1
		print('%-12s %7d pisos | itens mais comuns: %s' % (tipo, len(lista),
			', '.join('%d %s (%d)' % (i, nomes.get(i, '?'), n) for i, n in sorted(por_item.items(), key=lambda a: -a[1])[:8])))
		linhas.append('## %s: %d pisos' % (tipo, len(lista)))
		for i, n in sorted(por_item.items(), key=lambda a: -a[1])[:30]:
			ex = [p for p in lista if p[3] == i][:3]
			linhas.append('- %d %s: %d (ex.: %s)' % (i, nomes.get(i, '?'), n, '; '.join('%d,%d,%d' % p[:3] for p in ex)))
		linhas.append('')
	open('docs/auditoria_visual.md', 'w').write('\n'.join(linhas))
	if '--json' in sys.argv:
		json.dump({k: v for k, v in achados.items()}, open(sys.argv[sys.argv.index('--json') + 1], 'w'))


if __name__ == '__main__':
	main()
