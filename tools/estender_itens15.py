#!/usr/bin/env python3
"""
FolgaOt - poe no servidor os itens do Tibia 15 que o items.otb ainda nao conhece (com os graficos do Tibia 15 o cliente
desenha todos). Igual ao tools/estender_itens.py, mas as marcacoes (bloqueia, empilha, pega...) vem do appearances-*.dat
do Tibia 15 em vez do Tibia.dat do 8.60.

Ids do servidor:
  - cliente ate 45535: id do servidor = id do cliente + 20000 (igual ao estender_itens.py)
  - cliente 45536 a 65535: id do servidor = id do cliente - 30000 (15536 a 35535; a faixa 13000-20099 estava livre)

Uso (na pasta do servidor):
  python3 tools/estender_itens15.py <pasta data/things/1525> <canary/data/items/items.xml> [ids do cliente ...]
  python3 tools/estender_itens15.py <pasta> <items.xml> --mapa <otservbr.otbm>   (so os itens usados no mapa do Canary)
  python3 tools/estender_itens15.py <pasta> <items.xml> --validar               (compara com os itens que ja temos)
Pode rodar de novo: so cria o que ainda nao existe. Os itens novos ficam no items.xml entre os marcadores
"FOLGAOT ITENS TIBIA15" (o bloco e acrescentado, nunca reescrito); equipar e varinhas em arquivos proprios.
"""
import glob
import os
import re
import struct
import sys
import xml.etree.ElementTree as ET
from xml.sax.saxutils import quoteattr

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import estender_itens as ei  # noqa: E402
from ajustar_appearances import campos  # noqa: E402
from regra_otb import flags_do_dat, grupo_do_dat, topo_do_dat  # noqa: E402

XML = 'data/items/items.xml'
EQUIPAR = 'data/scripts/movements/folgaot_itens_tibia15.lua'
VARINHAS = 'data/scripts/weapons/folgaot_varinhas_tibia15.lua'


def servidor_de(cid):
	if cid <= 45535:
		return cid + 20000
	return cid - 30000


SIMPLES = {2: 'groundborder', 3: 'onbottom', 4: 'ontop', 5: 'container', 6: 'stackable', 7: 'usable', 8: 'forceuse',
	9: 'multiuse', 10: 'writable', 11: 'writableonce', 12: 'splash', 13: 'notwalkable', 14: 'notmoveable',
	15: 'blockprojectile', 16: 'notpathable', 18: 'pickupable', 19: 'fluid', 20: 'hangable', 22: 'rotateable',
	33: 'look'}


def atributos_da_aparencia(flags):
	"""marcacoes do appearances no mesmo formato do Tibia.dat (tools/ler_dat_completo.py)"""
	at = {}
	for f, t, v, raw in campos(flags):
		if f in SIMPLES and t == 0 and v:
			at[SIMPLES[f]] = True
		elif f == 1 and t == 2:  # bank: chao (velocidade)
			at['ground'] = next((v2 for f2, t2, v2, r2 in campos(v) if f2 == 1), 100)
		elif f == 21 and t == 2:  # hook
			for f2, t2, v2, r2 in campos(v):
				if f2 == 1 and v2:
					at['hooksouth'] = True
				if f2 == 2 and v2:
					at['hookeast'] = True
		elif f == 23 and t == 2:  # luz
			d = {f2: v2 for f2, t2, v2, r2 in campos(v)}
			at['light'] = (d.get(1, 0), d.get(2, 0))
		elif f == 27 and t == 2:  # altura
			at['elevation'] = next((v2 for f2, t2, v2, r2 in campos(v) if f2 == 1), 0)
	return at


def ler_aparencias(pasta):
	arq = [x for x in glob.glob(os.path.join(pasta, 'appearances-*.dat')) if not x.endswith('.lzma')][0]
	itens = {}
	for f, t, v, raw in campos(open(arq, 'rb').read()):
		if f != 1:
			continue
		oid, flags = 0, b''
		for f2, t2, v2, r2 in campos(v):
			if f2 == 1:
				oid = v2
			elif f2 == 3:
				flags = v2
		itens[oid] = atributos_da_aparencia(flags)
	return itens


def no_item(sid, cid, at):
	pr = struct.pack('<I', flags_do_dat(at))
	pr += bytes([0x10]) + struct.pack('<HH', 2, sid)
	pr += bytes([0x11]) + struct.pack('<HH', 2, cid)
	if 'ground' in at:
		pr += bytes([0x14]) + struct.pack('<HH', 2, at['ground'] if isinstance(at['ground'], int) else 100)
	if 'light' in at and isinstance(at['light'], tuple):
		pr += bytes([0x2A]) + struct.pack('<HHH', 4, at['light'][0], at['light'][1])
	t = topo_do_dat(at)
	if t is not None:
		pr += bytes([0x2B]) + struct.pack('<HB', 1, t)
	return bytes([ei.START, grupo_do_dat(at)]) + ei.escapar(pr) + bytes([ei.END])


def validar(ap):
	"""compara as marcacoes calculadas com as do nosso items.otb (itens que ja temos)"""
	sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
	from tabela_traducao import ler_otb
	d = open('data/items/items.otb', 'rb').read()
	otb = ler_otb('data/items/items.otb')
	# flags reais: rele o otb com as flags
	flags_reais = {}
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
		fl = struct.unpack('<I', pr[:4])[0]
		i, a = 4, {}
		while i < len(pr):
			ln = struct.unpack('<H', pr[i + 1:i + 3])[0]
			a[pr[i]] = pr[i + 3:i + 3 + ln]
			i += 3 + ln
		if 0x10 in a and 0x11 in a:
			flags_reais[struct.unpack('<H', a[0x10])[0]] = (g, fl, struct.unpack('<H', a[0x11])[0])
	MASCARA = 0x3FFFFF ^ (1 << 6) ^ (1 << 4) ^ (1 << 2)  # mexe pouco: ignora movel, multiuse e pathable
	certos = errados = grupos = 0
	exemplos = []
	for sid, (g, fl, cid) in flags_reais.items():
		if sid < 20100 or cid not in ap:
			continue
		at = ap[cid]
		if grupo_do_dat(at) != g:
			grupos += 1
		if (flags_do_dat(at) & MASCARA) == (fl & MASCARA):
			certos += 1
		else:
			errados += 1
			if len(exemplos) < 10:
				exemplos.append((sid, cid, hex(fl), hex(flags_do_dat(at))))
	print('itens do Tibia atual que ja temos: %d iguais, %d diferentes, %d com grupo diferente' % (certos, errados, grupos))
	print('exemplos:', exemplos)


def ids_do_mapa(otbm):
	"""ids de item (do cliente) usados no mapa do Canary (nos de item e chao dos pisos)"""
	d = open(otbm, 'rb').read()
	ids = set()
	i, n = 4, len(d)

	def u16(p):
		out = []
		while len(out) < 2:
			if d[p] == 0xFD:
				out.append(d[p + 1])
				p += 2
			else:
				out.append(d[p])
				p += 1
		return out[0] | out[1] << 8, p
	while i < n:
		b = d[i]
		if b == 0xFD:
			i += 2
			continue
		if b == 0xFE:
			t = d[i + 1]
			if t == 6:
				ids.add(u16(i + 2)[0])
			elif t in (5, 14):  # piso / piso de casa: chao no atributo 9
				p = i + 2 + 2 + (4 if t == 14 else 0)
				q = p
				# atributos do piso: 3 (flags, 4 bytes) e 9 (item, 2 bytes)
				for _ in range(3):
					if d[q] == 3:
						q += 5
					elif d[q] == 9:
						ids.add(u16(q + 1)[0])
						break
					else:
						break
			i += 2
			continue
		i += 1
	return ids


def main():
	if len(sys.argv) < 3:
		print(__doc__)
		sys.exit(1)
	ap = ler_aparencias(sys.argv[1])
	if '--validar' in sys.argv:
		validar(ap)
		return
	canary = ei.ler_canary(sys.argv[2])
	d, fim, mapa, _ = ei.ler_otb(ei.OTB)
	usados = set(mapa.values())
	if '--mapa' in sys.argv:
		pedidos = ids_do_mapa(sys.argv[sys.argv.index('--mapa') + 1])
	else:
		pedidos = {int(x) for x in sys.argv[3:] if x.isdigit()} or set(ap)
	novos = sorted(c for c in pedidos if c in ap and c >= 100 and c not in mapa and c <= 65535 + 30000)
	novos = [c for c in novos if servidor_de(c) not in usados and 100 <= servidor_de(c) <= 65535]
	if not novos:
		print('nada novo: o items.otb ja tem esses itens')
		return
	for chave, tabela in (('shoottype', 'shootTypeNames'), ('effect', 'magicEffectNames')):
		nomes = ei.nomes_do_fonte(tabela)
		if nomes:
			ei.VALORES[chave] = nomes
	corpo = b''.join(no_item(servidor_de(c), c, ap[c]) for c in novos)
	open(ei.OTB, 'wb').write(d[:fim] + corpo + d[fim:])
	todos = dict(mapa)
	for c in novos:
		todos[c] = servidor_de(c)

	def servidor(cid):
		return todos.get(cid)

	linhas = []
	equipar, varinhas = {}, []
	for c in novos:
		sid = servidor_de(c)
		el = canary.get(c)
		cab = '\t<item id="%d"' % sid
		atributos = []
		if el is not None:
			for k in ('article', 'name', 'plural'):
				v = el.get(k)
				if v and k == 'article' and v in ('a', 'an') and el.get('name'):
					# o items.xml do Canary poe "an" em todos os soul cores: acerta pelo comeco do nome
					v = 'an' if el.get('name')[0].lower() in 'aeiou' else 'a'
				if v:
					cab += ' %s=%s' % (k, quoteattr(v))
			attrs = list(el.findall('attribute'))
			for a in el.findall('attribute'):
				if (a.get('key') or '').lower() == 'script' and 'moveevent' in (a.get('value') or ''):
					dentro = {(b.get('key') or '').lower(): b.get('value') for b in a.findall('attribute')}
					vocs = []
					for b in a.findall('attribute'):
						if (b.get('key') or '').lower() == 'vocation' and b.get('value'):
							for parte in b.get('value').split(','):
								nome = parte.split(';')[0].strip()
								if nome and 'monk' not in nome.lower():
									vocs.append(nome)
					if (dentro.get('weapontype') or '').lower() == 'wand' and dentro.get('fromdamage'):
						varinhas.append((sid, int(dentro.get('level') or 0), int(dentro.get('mana') or 0),
							int(dentro['fromdamage']), int(dentro.get('todamage') or dentro['fromdamage']),
							(dentro.get('wandtype') or '').lower(), vocs))
					if dentro.get('slot'):
						equipar.setdefault((dentro['slot'].lower(), int(dentro.get('level') or 0), tuple(vocs)), []).append(sid)
						attrs.append(ET.Element('attribute', {'key': 'slot', 'value': dentro['slot']}))
			for a in attrs:
				k, v = (a.get('key') or '').lower(), a.get('value')
				if k == 'slot' and v:
					k, v = 'slottype', {'armor': 'body'}.get(v.lower(), v.lower())
					if v in ('hand', 'shield', 'right-hand'):
						continue
				if k == 'weapontype' and v:
					v = {'spellbook': 'shield', 'ammo': 'ammunition', 'missile': 'distance'}.get(v.lower(), v.lower())
				if k not in ei.CHAVES or v is None:
					continue
				if k in ei.VALORES and v.lower() not in ei.VALORES[k]:
					continue
				if k in ei.CHAVES_ID:
					try:
						v = servidor(int(v))
					except ValueError:
						v = None
					if not v:
						continue
					v = str(v)
				atributos.append('\t\t<attribute key=%s value=%s />' % (quoteattr(k), quoteattr(v)))
		if atributos:
			linhas.append(cab + '>')
			linhas += atributos
			linhas.append('\t</item>')
		else:
			linhas.append(cab + ' />')

	s = open(XML, encoding='latin-1').read()
	bloco = '\n'.join(linhas).encode('latin-1', 'replace').decode('latin-1')
	fim_marca = '\t<!-- FOLGAOT ITENS TIBIA15 FIM -->'
	if fim_marca in s:
		s = s.replace(fim_marca, bloco + '\n' + fim_marca)
	else:
		i = s.rfind('</items>')
		s = s[:i].rstrip() + '\n\t<!-- FOLGAOT ITENS TIBIA15 INICIO (tools/estender_itens15.py) -->\n' + bloco + '\n' + fim_marca + '\n' + s[i:]
	open(XML, 'w', encoding='latin-1').write(s)

	# equipar e varinhas: acrescenta aos arquivos proprios (nao mexe nos do estender_itens.py)
	ei.EQUIPAR, ei.VARINHAS = EQUIPAR, VARINHAS
	antigos_eq, antigos_va = {}, []
	if os.path.exists(EQUIPAR):
		for m in re.finditer(r'registrar\("equip", "([^"]+)", (\d+), \{([^}]*)\}, \{([^}]*)\}\)', open(EQUIPAR).read()):
			vocs = tuple(re.findall(r'"([^"]+)"', m.group(3)))
			antigos_eq.setdefault((m.group(1), int(m.group(2)), vocs), []).extend(int(x) for x in m.group(4).split(','))
	if os.path.exists(VARINHAS):
		for m in re.finditer(r'varinha\((\d+), (\d+), (\d+), (\d+), (\d+), "([^"]*)", \{([^}]*)\}\)', open(VARINHAS).read()):
			antigos_va.append((int(m.group(1)), int(m.group(2)), int(m.group(3)), int(m.group(4)), int(m.group(5)), m.group(6),
				re.findall(r'"([^"]+)"', m.group(7))))
	for k, v in equipar.items():
		antigos_eq.setdefault(k, []).extend(v)
	ei.gravar_equipar(antigos_eq)
	ei.gravar_varinhas(antigos_va + varinhas)
	print('itens novos: %d (servidor %s); equipaveis: %d; varinhas: %d' % (
		len(novos), ', '.join(sorted({'%d-%d' % (servidor_de(novos[0]), servidor_de(max(c for c in novos if c <= 45535) if any(c <= 45535 for c in novos) else novos[0]))})),
		sum(len(v) for v in equipar.values()), len(varinhas)))


if __name__ == '__main__':
	main()
