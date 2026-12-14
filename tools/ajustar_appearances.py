#!/usr/bin/env python3
"""
FolgaOt - ajusta o appearances-*.dat dos graficos do Tibia 15 (pasta data/things/1525 do cliente).

Uso:
  python3 tools/ajustar_appearances.py <pasta com appearances-*.dat> semmultiuse 25060 [outros ids...]
      tira a marcacao "usar com" (multiuse) dos itens (ex.: santuario de imbuement, para o clique abrir a janela direto)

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


def main():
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
