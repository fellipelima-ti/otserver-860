#!/usr/bin/env python3
"""
FolgaOt - tira uma marcacao simples (sem dados) de itens do Tibia.dat do cliente e, com --otb, a mesma do items.otb.

Uso:
  python3 tools/ajustar_dat.py <pasta com Tibia.dat> <marcacao> <id do cliente>...
  python3 tools/ajustar_dat.py --otb <marcacao> <id do servidor>...
Marcacoes: multiuse (o item pede "usar com"; sem ela, o clique e um "usar" normal).
Pode rodar de novo: se ja estiver sem a marcacao, nao muda nada. So usa a biblioteca padrao do Python.
"""
import os
import struct
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from ler_dat import ATTR  # noqa: E402

MARCAS_DAT = {'multiuse': 7}
MARCAS_OTB = {'multiuse': 1 << 4}  # FLAG_USEABLE do items.otb
ESC, START, END = 0xFD, 0xFE, 0xFF


def ajustar_dat(pasta, marca, ids):
	caminho = os.path.join(pasta, 'Tibia.dat')
	d = bytearray(open(caminho, 'rb').read())
	itens = struct.unpack('<H', d[4:6])[0]
	alvo = MARCAS_DAT[marca]
	ids = set(ids)
	p = 12
	tirados = 0
	for cid in range(100, itens + 1):
		ini = p
		while True:
			a = d[p]
			if a == 0xFF:
				p += 1
				break
			nome, tam = ATTR[a]
			if cid in ids and a == alvo:
				del d[p]
				tirados += 1
				continue
			p += 1
			if nome == 'market':
				p += 6
				ln = struct.unpack('<H', d[p:p + 2])[0]
				p += 2 + ln + 4
			else:
				p += tam
		w, h = d[p], d[p + 1]
		p += 2
		if w > 1 or h > 1:
			p += 1
		layers, px, py, pz, frames = d[p:p + 5]
		p += 5 + 4 * w * h * layers * px * py * pz * frames
		del ini
	if tirados:
		open(caminho + '.novo', 'wb').write(bytes(d))
		os.replace(caminho + '.novo', caminho)
	print('   cliente: %s tirado de %d item(ns)' % (marca, tirados))


def ajustar_otb(marca, ids):
	caminho = 'data/items/items.otb'
	d = bytearray(open(caminho, 'rb').read())
	bit = MARCAS_OTB[marca]
	ids = set(ids)
	feitos = 0
	p = 4 + 2
	while d[p] not in (START, END):  # props da raiz
		p += 2 if d[p] == ESC else 1
	while d[p] == START:
		ini = p + 2
		# le os props sem escape, guardando onde cada byte esta no arquivo
		pos, raw = [], bytearray()
		q = ini
		while d[q] not in (START, END):
			if d[q] == ESC:
				q += 1
			pos.append(q)
			raw.append(d[q])
			q += 1
		sid = None
		i = 4
		while i + 3 <= len(raw):
			k, ln = raw[i], struct.unpack('<H', raw[i + 1:i + 3])[0]
			if k == 0x10:
				sid = struct.unpack('<H', raw[i + 3:i + 5])[0]
				break
			i += 3 + ln
		if sid in ids:
			fl = struct.unpack('<I', raw[:4])[0]
			if fl & bit:
				novo = struct.pack('<I', fl & ~bit)
				# so troca se nenhum byte das flags mudar de "precisa de escape" (para nao mudar o tamanho)
				if all((b in (ESC, START, END)) == (raw[j] in (ESC, START, END)) for j, b in enumerate(novo)):
					for j in range(4):
						d[pos[j]] = novo[j]
					feitos += 1
				else:
					print('   AVISO: item %d precisa de ajuste com escape; nao mudado' % sid)
		# pula o no inteiro (com filhos)
		prof = 0
		q = p
		while True:
			b = d[q]
			if b == ESC:
				q += 2
				continue
			if b == START:
				prof += 1
			elif b == END:
				prof -= 1
				if prof == 0:
					q += 1
					break
			q += 1
		p = q
	open(caminho, 'wb').write(bytes(d))
	print('   servidor: %s tirado de %d item(ns)' % (marca, feitos))


def main():
	if len(sys.argv) < 4:
		print(__doc__)
		sys.exit(1)
	if sys.argv[1] == '--otb':
		ajustar_otb(sys.argv[2], [int(x) for x in sys.argv[3:]])
	else:
		ajustar_dat(sys.argv[1], sys.argv[2], [int(x) for x in sys.argv[3:]])


if __name__ == '__main__':
	main()
