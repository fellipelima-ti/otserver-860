#!/usr/bin/env python3
"""FolgaOt - lista os teleportes de um .otbm (posicao -> destino). Uso: python3 tools/listar_teleportes.py mapa.otbm"""
import struct, sys
ESC, START, END = 0xFD, 0xFE, 0xFF

def props(d, p):
	out = bytearray()
	while True:
		b = d[p]
		if b == ESC: out.append(d[p + 1]); p += 2
		elif b in (START, END): return bytes(out), p
		else: out.append(b); p += 1

def pular(d, p):
	prof = 0
	while True:
		b = d[p]
		if b == ESC: p += 2; continue
		if b == START: prof += 1
		elif b == END:
			prof -= 1
			if prof == 0: return p + 1
		p += 1

def teleportes(caminho):
	d = open(caminho, 'rb').read()
	p = 6; _, p = props(d, p); p += 2; _, p = props(d, p)
	res = []
	while d[p] == START:
		if d[p + 1] != 4:
			p = pular(d, p); continue
		p += 2
		pr, p = props(d, p)
		bx, by, bz = struct.unpack('<HHB', pr[:5])
		while d[p] == START:
			tipo = d[p + 1]; p += 2
			pr, p = props(d, p)
			x, y = bx + pr[0], by + pr[1]
			while d[p] == START:
				if d[p + 1] == 6:
					p2 = p + 2
					ip, p2 = props(d, p2)
					iid = struct.unpack('<H', ip[:2])[0]
					i = 2
					dest = None
					while i < len(ip):
						a = ip[i]; i += 1
						if a == 8:  # OTBM_ATTR_TELE_DEST
							dest = struct.unpack('<HHB', ip[i:i + 5]); i += 5
						elif a in (4, 5, 15, 14, 16, 22):  # aid, uid, count, charges, ...
							i += {4: 2, 5: 2, 15: 1, 14: 1, 16: 2, 22: 1}[a]
						elif a in (6, 7):  # text / desc
							ln = struct.unpack('<H', ip[i:i + 2])[0]; i += 2 + ln
						else:
							break
					if dest:
						res.append(((x, y, bz), iid, dest))
				p = pular(d, p)
			p += 1
		p += 1
	return res

if __name__ == '__main__':
	for pos, iid, dest in teleportes(sys.argv[1]):
		print(pos, iid, dest)
