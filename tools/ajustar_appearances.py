#!/usr/bin/env python3
"""
FolgaOt - ajusta o appearances-*.dat dos graficos do Tibia 15 (pasta data/things/1525 do cliente).

Uso:
  python3 tools/ajustar_appearances.py <pasta com appearances-*.dat> semmultiuse 25060 [outros ids...]
      tira a marcacao "usar com" (multiuse) dos itens (ex.: santuario de imbuement, para o clique abrir a janela direto)
  python3 tools/ajustar_appearances.py <pasta com appearances-*.dat> sincronizar data/items/items.otb
      deixa empilhavel / fluido / poca (as marcacoes que fazem o servidor mandar a quantidade do item) igual ao
      items.otb do servidor. Sem isso o cliente le um byte a mais ou a menos e o mapa se desencontra
      (no Tibia 15 muitos itens viraram empilhaveis, como ossos e lixo, e no 8.60 nao sao).

So usa a biblioteca padrao do Python. Pode rodar de novo: se o item ja estiver ajustado, nao muda nada.
"""
import glob
import os
import sys


def varint(b, p):
	r = s = 0
	while True:
		c = b[p]
		p += 1
		r |= (c & 0x7F) << s
		s += 7
		if c < 0x80:
			return r, p


def enc_varint(n):
	o = bytearray()
	while True:
		c = n & 0x7F
		n >>= 7
		if n:
			o.append(c | 0x80)
		else:
			o.append(c)
			return bytes(o)


def campos(b):
	"""(numero do campo, tipo, valor, bytes originais do campo inteiro)"""
	p = 0
	while p < len(b):
		ini = p
		k, p = varint(b, p)
		f, t = k >> 3, k & 7
		if t == 0:
			v, p = varint(b, p)
		elif t == 2:
			ln, p = varint(b, p)
			v = b[p:p + ln]
			p += ln
		elif t == 5:
			v = b[p:p + 4]
			p += 4
		elif t == 1:
			v = b[p:p + 8]
			p += 8
		else:
			raise ValueError('tipo protobuf %d' % t)
		yield f, t, v, b[ini:p]


def campo_bytes(f, v):
	return enc_varint(f << 3 | 2) + enc_varint(len(v)) + v


def sem_multiuse(obj):
	"""devolve o objeto sem o campo multiuse (9) dentro de flags (3), ou None se nao mudou"""
	saida = bytearray()
	mudou = False
	for f, t, v, raw in campos(obj):
		if f == 3 and t == 2:
			novo = bytearray()
			for f2, t2, v2, raw2 in campos(v):
				if f2 == 9:
					mudou = True
					continue
				novo += raw2
			saida += campo_bytes(3, bytes(novo))
		else:
			saida += raw
	return bytes(saida) if mudou else None


FLAG_EMPILHAVEL, FLAG_POCA, FLAG_FLUIDO = 6, 12, 19
GRUPO_POCA, GRUPO_FLUIDO = 11, 12


def ler_otb(caminho):
	"""{client id: marcacao esperada (6, 12, 19) ou 0 se o servidor nao manda quantidade}"""
	import struct
	d = open(caminho, 'rb').read()
	ESC, START, END = 0xFD, 0xFE, 0xFF

	def props(p):
		o = bytearray()
		while True:
			b = d[p]
			if b == ESC:
				o.append(d[p + 1])
				p += 2
			elif b in (START, END):
				return bytes(o), p
			else:
				o.append(b)
				p += 1

	p = 6
	_, p = props(p)
	esperado = {}
	while d[p] == START:
		g = d[p + 1]
		p += 2
		pr, p = props(p)
		while d[p] == START:
			prof = 0
			while True:
				b = d[p]
				if b == ESC:
					p += 2
					continue
				if b == START:
					prof += 1
				elif b == END:
					prof -= 1
					if prof == 0:
						p += 1
						break
				p += 1
		p += 1
		flags = struct.unpack('<I', pr[0:4])[0]
		i, at = 4, {}
		while i < len(pr):
			ln = struct.unpack('<H', pr[i + 1:i + 3])[0]
			at[pr[i]] = pr[i + 3:i + 3 + ln]
			i += 3 + ln
		if 0x11 not in at:
			continue
		cid = struct.unpack('<H', at[0x11])[0]
		if g == GRUPO_FLUIDO:
			quer = FLAG_FLUIDO
		elif g == GRUPO_POCA:
			quer = FLAG_POCA
		elif flags & (1 << 7):
			quer = FLAG_EMPILHAVEL
		else:
			quer = 0
		esperado.setdefault(cid, quer)
	return esperado


def sincronizar(obj, quer):
	"""devolve o objeto com as marcacoes de quantidade iguais as do servidor, ou None se ja estava igual"""
	saida = bytearray()
	mudou = False
	tem_flags = False
	for f, t, v, raw in campos(obj):
		if f == 3 and t == 2:
			tem_flags = True
			novo = bytearray()
			tem = set()
			for f2, t2, v2, raw2 in campos(v):
				if f2 in (FLAG_EMPILHAVEL, FLAG_POCA, FLAG_FLUIDO) and t2 == 0:
					if v2 and f2 != quer:
						mudou = True
						continue
					if v2:
						tem.add(f2)
				novo += raw2
			if quer and quer not in tem:
				novo += enc_varint(quer << 3) + b'\x01'
				mudou = True
			saida += campo_bytes(3, bytes(novo))
		else:
			saida += raw
	if not tem_flags and quer:
		saida += campo_bytes(3, enc_varint(quer << 3) + b'\x01')
		mudou = True
	return bytes(saida) if mudou else None


def main():
	if len(sys.argv) == 4 and sys.argv[2] == 'sincronizar':
		esperado = ler_otb(sys.argv[3])
		for arq in [a for a in glob.glob(os.path.join(sys.argv[1], 'appearances-*.dat')) if not a.endswith('.lzma')]:
			d = open(arq, 'rb').read()
			saida = bytearray()
			n = 0
			for f, t, v, raw in campos(d):
				if f == 1 and t == 2:
					oid = 0
					for f2, t2, v2, raw2 in campos(v):
						if f2 == 1:
							oid = v2
							break
					if oid in esperado:
						novo = sincronizar(v, esperado[oid])
						if novo is not None:
							saida += campo_bytes(1, novo)
							n += 1
							continue
				saida += raw
			if n:
				open(arq, 'wb').write(saida)
			print('%s: %d itens ajustados para o items.otb' % (os.path.basename(arq), n))
		return
	if len(sys.argv) < 4 or sys.argv[2] != 'semmultiuse':
		print(__doc__)
		sys.exit(1)
	arqs = [a for a in glob.glob(os.path.join(sys.argv[1], 'appearances-*.dat')) if not a.endswith('.lzma')]
	if not arqs:
		sys.exit('appearances-*.dat nao encontrado em ' + sys.argv[1])
	ids = {int(x) for x in sys.argv[3:]}
	for arq in arqs:
		d = open(arq, 'rb').read()
		saida = bytearray()
		ajustados = []
		for f, t, v, raw in campos(d):
			if f == 1 and t == 2:
				oid = 0
				for f2, t2, v2, raw2 in campos(v):
					if f2 == 1:
						oid = v2
						break
				if oid in ids:
					novo = sem_multiuse(v)
					if novo is not None:
						saida += campo_bytes(1, novo)
						ajustados.append(oid)
						continue
			saida += raw
		if ajustados:
			open(arq, 'wb').write(saida)
		print('%s: %s' % (os.path.basename(arq), ('sem multiuse: ' + ', '.join(map(str, ajustados))) if ajustados else 'nada a mudar'))


if __name__ == '__main__':
	main()
