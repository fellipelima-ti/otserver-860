#!/usr/bin/env python3
"""FolgaOt - le o Tibia.dat estendido e devolve {client id: {atributo: valor}} dos itens."""
import struct
import sys

sys.path.insert(0, __file__.rsplit('/', 1)[0])
from ler_dat import ATTR  # noqa: E402


def ler(caminho):
	d = open(caminho, 'rb').read()
	_, itens = struct.unpack('<IH', d[:6])
	p = 12
	out = {}
	for idx in range(100, itens + 1):
		at = {}
		while True:
			a = d[p]
			p += 1
			if a == 0xFF:
				break
			nome, tam = ATTR[a]
			if nome == 'market':
				p += 6
				ln = struct.unpack('<H', d[p:p + 2])[0]
				p += 2 + ln + 4
				at[nome] = True
				continue
			if tam == 2:
				at[nome] = struct.unpack('<H', d[p:p + 2])[0]
			elif tam == 4:
				at[nome] = struct.unpack('<HH', d[p:p + 4])
			else:
				at[nome] = True
			p += tam
		w, h = d[p], d[p + 1]
		p += 2
		if w > 1 or h > 1:
			p += 1
		layers, px, py, pz, frames = d[p:p + 5]
		p += 5
		p += w * h * layers * px * py * pz * frames * 4
		at['_frames'] = frames
		out[idx] = at
	return out
