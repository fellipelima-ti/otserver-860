#!/usr/bin/env python3
"""
FolgaOt - tabela para traduzir ids de item de outro items.otb para o nosso, usando o
desenho (client id) como ponte: item do mapa de origem -> item nosso com o mesmo desenho.

Uso: python3 tools/tabela_traducao.py ORIGEM_items.otb data/items/items.otb SAIDA.json
"""
import json
import struct
import sys
from collections import defaultdict


def ler_otb(caminho):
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
	out = {}
	while d[p] == START:
		g = d[p + 1]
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
		i = 4
		at = {}
		while i < len(pr):
			a = pr[i]
			ln = struct.unpack('<H', pr[i + 1:i + 3])[0]
			at[a] = pr[i + 3:i + 3 + ln]
			i += 3 + ln
		if 0x10 in at:
			sid = struct.unpack('<H', at[0x10])[0]
			cid = struct.unpack('<H', at[0x11])[0] if 0x11 in at else 0
			out[sid] = (g, cid)
	return out


def main():
	origem, nosso, saida = sys.argv[1:4]
	o = ler_otb(origem)
	n = ler_otb(nosso)
	por_cid = defaultdict(list)
	for sid, (g, cid) in n.items():
		if cid:
			por_cid[cid].append((sid, g))
	tabela = {}
	sem_par = []
	for sid, (g, cid) in o.items():
		if not cid:
			continue
		cands = por_cid.get(cid)
		if not cands:
			sem_par.append(sid)
			continue
		ids = [s for s, _ in cands]
		if sid in ids:
			continue  # mesmo id e mesmo desenho: nao muda
		mesmo_grupo = [s for s, gg in cands if gg == g]
		novo = min(mesmo_grupo) if mesmo_grupo else min(ids)
		tabela[sid] = novo
	json.dump({str(k): v for k, v in sorted(tabela.items())}, open(saida, 'w'), indent=0)
	print('itens de origem: %d | traduzidos: %d | sem desenho correspondente: %d' % (len(o), len(tabela), len(sem_par)))


if __name__ == '__main__':
	main()
