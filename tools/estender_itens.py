#!/usr/bin/env python3
"""
FolgaOt - poe no servidor os itens novos que o nosso cliente ja desenha.

O Tibia.dat do nosso OTClient tem ~37 mil itens; o items.otb do servidor so conhecia os
~11 mil do 8.60. Este script cria no items.otb (e no items.xml) cada item que falta:
  id do servidor = id do cliente + 20000  (ex.: cliente 21000 -> servidor 41000)
As marcacoes (bloqueia, empilha, pega...) vem do Tibia.dat (tools/regra_otb.py);
nome, peso, porta, container etc. vem do items.xml do Canary (opentibiabr), onde o id e o do cliente.

Uso (na pasta do servidor):
  python3 tools/estender_itens.py <Tibia.dat> <canary/data/items/items.xml>
Pode rodar de novo: so cria o que ainda nao existe.
"""
import re
import struct
import sys
import xml.etree.ElementTree as ET
from xml.sax.saxutils import quoteattr

sys.path.insert(0, __file__.rsplit('/', 1)[0])
from ler_dat_completo import ler  # noqa: E402
from regra_otb import flags_do_dat, grupo_do_dat, topo_do_dat  # noqa: E402

OTB = 'data/items/items.otb'
XML = 'data/items/items.xml'
DESLOCAMENTO = 20000
ESC, START, END = 0xFD, 0xFE, 0xFF

CHAVES = set('''type description runespellname weight showcount armor defense extradef attack attackspeed rotateto
moveable movable blockprojectile ignoreblocking allowpickupable pickupable floorchange corpsetype containersize
fluidsource fluidcontainer readable writeable maxtextlen writeonceitemid weapontype slottype ammotype shoottype effect
range stopduration decayto transformequipto transformdeequipto duration showduration charges showcharges showattributes
hitchance maxhitchance invisible speed healthgain healthticks managain manaticks manashield skillsword skillaxe skillclub
skilldist skillfish skillshield skillfist maxhitpoints maxhitpointspercent maxmanapoints maxmanapointspercent magicpoints
magiclevelpoints magicpointspercent criticalhitchance criticalhitamount lifeleechchance lifeleechamount manaleechchance
manaleechamount absorbpercentall absorbpercentallelements absorbpercentelements absorbpercentmagic absorbpercentenergy
absorbpercentfire absorbpercentpoison absorbpercentearth absorbpercentice absorbpercentholy absorbpercentdeath
absorbpercentlifedrain absorbpercentmanadrain absorbpercentdrown absorbpercentphysical absorbpercenthealing
partnerdirection leveldoor maletransformto femaletransformto transformto destroyto elementice elementearth elementfire
elementenergy elementdeath elementholy walkstack blocking allowdistread'''.split())
CHAVES_ID = {'rotateto', 'decayto', 'transformequipto', 'transformdeequipto', 'maletransformto', 'femaletransformto',
	'transformto', 'destroyto', 'writeonceitemid'}
VALORES = {
	'type': {'key', 'magicfield', 'container', 'depot', 'mailbox', 'trashholder', 'teleport', 'door', 'bed', 'rune'},
	'weapontype': {'sword', 'club', 'axe', 'shield', 'distance', 'wand', 'ammunition'},
	'slottype': {'head', 'body', 'legs', 'feet', 'backpack', 'two-handed', 'right-hand', 'left-hand', 'necklace', 'ring', 'ammo', 'hand'},
	'floorchange': {'down', 'north', 'south', 'southalt', 'west', 'east', 'eastalt'},
}


def nomes_do_fonte(tabela):
	"""nomes aceitos pelo servidor (src/tools.cpp), ex.: shootTypeNames."""
	try:
		f = open('src/tools.cpp', encoding='latin-1').read()
	except OSError:
		return None
	m = re.search(tabela + r' = \{(.*?)\n\};', f, re.S)
	return set(re.findall(r'\{"([^"]+)"', m.group(1))) if m else None


def ler_otb(caminho):
	"""devolve (bytes, posicao do END da raiz, {cliente: servidor}, maior servidor)."""
	d = open(caminho, 'rb').read()

	def props(p):
		out = bytearray()
		while d[p] not in (START, END):
			if d[p] == ESC:
				p += 1
			out.append(d[p])
			p += 1
		return bytes(out), p

	def pular(p):
		p += 2
		while True:
			if d[p] == ESC:
				p += 2
			elif d[p] == START:
				p = pular(p)
			elif d[p] == END:
				return p + 1
			else:
				p += 1

	p = 4 + 2  # identificador + START + tipo da raiz
	_, p = props(p)
	mapa, maior = {}, 0
	while d[p] == START:
		ini = p
		p += 2
		pr, p = props(p)
		while d[p] == START:
			p = pular(p)
		p += 1
		i, a = 4, {}
		while i < len(pr):
			k, ln = pr[i], struct.unpack('<H', pr[i + 1:i + 3])[0]
			a[k] = pr[i + 3:i + 3 + ln]
			i += 3 + ln
		sid = struct.unpack('<H', a[0x10])[0] if 0x10 in a else 0
		cid = struct.unpack('<H', a[0x11])[0] if 0x11 in a else 0
		maior = max(maior, sid)
		if cid and cid not in mapa:
			mapa[cid] = sid
		del ini
	assert d[p] == END
	return d, p, mapa, maior


def escapar(b):
	out = bytearray()
	for x in b:
		if x in (ESC, START, END):
			out.append(ESC)
		out.append(x)
	return bytes(out)


def no_item(cid, at):
	pr = struct.pack('<I', flags_do_dat(at))
	pr += bytes([0x10]) + struct.pack('<HH', 2, cid + DESLOCAMENTO)
	pr += bytes([0x11]) + struct.pack('<HH', 2, cid)
	if 'ground' in at:
		pr += bytes([0x14]) + struct.pack('<HH', 2, at['ground'] if isinstance(at['ground'], int) else 100)
	if 'light' in at and isinstance(at['light'], tuple):
		pr += bytes([0x2A]) + struct.pack('<HHH', 4, at['light'][0], at['light'][1])
	t = topo_do_dat(at)
	if t is not None:
		pr += bytes([0x2B]) + struct.pack('<HB', 1, t)
	return bytes([START, grupo_do_dat(at)]) + escapar(pr) + bytes([END])


def ler_canary(caminho):
	"""{id cliente: elemento <item>} (expande fromid/toid)."""
	itens = {}
	for el in ET.parse(caminho).getroot().iter('item'):
		if el.get('id'):
			itens[int(el.get('id'))] = el
		elif el.get('fromid') and el.get('toid'):
			for i in range(int(el.get('fromid')), int(el.get('toid')) + 1):
				itens[i] = el
	return itens


EQUIPAR = 'data/scripts/movements/folgaot_itens_novos.lua'


def gravar_equipar(equipar):
	"""equipar/desequipar dos itens novos: aplica os bonus (skill, velocidade...) e pede level/vocacao."""
	out = ['-- FolgaOt: equipar os itens do Tibia atual (gerado por tools/estender_itens.py; nao edite a mao)',
		'local function registrar(tipo, slot, level, vocacoes, ids)',
		'\tlocal ev = MoveEvent()',
		'\tev:type(tipo)',
		'\tif tipo == "equip" then',
		'\t\tfunction ev.onEquip(player, item, s, isCheck) return true end',
		'\telse',
		'\t\tfunction ev.onDeEquip(player, item, s, isCheck) return true end',
		'\tend',
		'\tev:slot(slot)',
		'\tif tipo == "equip" and level > 0 then ev:level(level) end',
		'\tif tipo == "equip" then',
		'\t\tfor i, v in ipairs(vocacoes) do ev:vocation(v, true, i == #vocacoes) end',
		'\tend',
		'\tev:id(unpack(ids))',
		'\tev:register()',
		'end',
		'']
	for (slot, level, vocs), ids in sorted(equipar.items()):
		vl = '{%s}' % ', '.join('"%s"' % v for v in vocs)
		for i in range(0, len(ids), 150):
			parte = ', '.join(str(x) for x in ids[i:i + 150])
			for tipo in ('equip', 'deequip'):
				out.append('registrar("%s", "%s", %d, %s, {%s})' % (tipo, slot, level, vl, parte))
	open(EQUIPAR, 'w', encoding='latin-1').write('\n'.join(out) + '\n')


VARINHAS = 'data/scripts/weapons/folgaot_varinhas_novas.lua'


def gravar_varinhas(varinhas):
	"""varinhas e cajados do Tibia atual: dano, mana, level e vocacao do Canary."""
	out = ['-- FolgaOt: varinhas e cajados do Tibia atual (gerado por tools/estender_itens.py; nao edite a mao)',
		'local function varinha(id, level, mana, minimo, maximo, elemento, vocacoes)',
		'\tlocal w = Weapon(WEAPON_WAND)',
		'\tw:id(id)',
		'\tw:level(level)',
		'\tw:mana(mana)',
		'\tw:damage(minimo, maximo)',
		'\tif elemento ~= "" then w:element(elemento) end',
		'\tfor i, v in ipairs(vocacoes) do w:vocation(v, true, i == #vocacoes) end',
		'\tw:register()',
		'end',
		'']
	elementos = {'earth', 'ice', 'energy', 'fire', 'death', 'holy'}
	for sid, level, mana, a, b, el, vocs in varinhas:
		out.append('varinha(%d, %d, %d, %d, %d, "%s", {%s})' % (sid, level, mana, a, b, el if el in elementos else '',
			', '.join('"%s"' % v for v in vocs)))
	open(VARINHAS, 'w', encoding='latin-1').write('\n'.join(out) + '\n')


def main():
	if len(sys.argv) < 3:
		print(__doc__)
		sys.exit(1)
	dat = ler(sys.argv[1])
	canary = ler_canary(sys.argv[2])
	for chave, tabela in (('shoottype', 'shootTypeNames'), ('effect', 'magicEffectNames')):
		nomes = nomes_do_fonte(tabela)
		if nomes:
			VALORES[chave] = nomes
	d, fim, mapa, maior = ler_otb(OTB)
	novos = sorted(cid for cid in dat if cid not in mapa and cid + DESLOCAMENTO not in mapa.values())
	assert maior < DESLOCAMENTO or all(cid + DESLOCAMENTO > maior for cid in novos), 'ids do servidor ja usados'
	if not novos:
		print('nada novo: o items.otb ja tem todos os itens do cliente')
		return

	def servidor(cid):
		if cid in mapa:
			return mapa[cid]
		if cid in dat:
			return cid + DESLOCAMENTO
		return None

	corpo = b''.join(no_item(cid, dat[cid]) for cid in novos)
	open(OTB, 'wb').write(d[:fim] + corpo + d[fim:])

	equipar = {}  # (slot, level, vocacoes) -> [ids]
	varinhas = []  # (id, level, mana, dano min, dano max, elemento, vocacoes)
	linhas = ['\t<!-- FOLGAOT ITENS NOVOS INICIO (tools/estender_itens.py; id = id do cliente + %d) -->' % DESLOCAMENTO]
	com_nome = 0
	for cid in novos:
		el = canary.get(cid)
		cab = '\t<item id="%d"' % (cid + DESLOCAMENTO)
		atributos = []
		if el is not None:
			for k in ('article', 'name', 'plural'):
				if el.get(k):
					cab += ' %s=%s' % (k, quoteattr(el.get(k)))
			com_nome += bool(el.get('name'))
			attrs = list(el.findall('attribute'))
			for a in el.findall('attribute'):
				# slot, level e vocacao ficam dentro de <attribute key="script" value="moveevent">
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
						varinhas.append((cid + DESLOCAMENTO, int(dentro.get('level') or 0), int(dentro.get('mana') or 0),
							int(dentro['fromdamage']), int(dentro.get('todamage') or dentro['fromdamage']),
							(dentro.get('wandtype') or '').lower(), vocs))
					if dentro.get('slot'):
						equipar.setdefault((dentro['slot'].lower(), int(dentro.get('level') or 0), tuple(vocs)), []).append(cid + DESLOCAMENTO)
						attrs.append(ET.Element('attribute', {'key': 'slot', 'value': dentro['slot']}))
			for a in attrs:
				k, v = (a.get('key') or '').lower(), a.get('value')
				if k == 'slot' and v:
					# o Canary chama de "slot" (armor = corpo); maos e escudos o servidor ja sabe
					k, v = 'slottype', {'armor': 'body'}.get(v.lower(), v.lower())
					if v in ('hand', 'shield', 'right-hand'):
						continue
				if k == 'weapontype' and v:
					v = {'spellbook': 'shield', 'ammo': 'ammunition', 'missile': 'distance'}.get(v.lower(), v.lower())
				if k not in CHAVES or v is None:
					continue
				if k in VALORES and v.lower() not in VALORES[k]:
					continue
				if k in CHAVES_ID:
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
	linhas.append('\t<!-- FOLGAOT ITENS NOVOS FIM -->')

	s = open(XML, encoding='latin-1').read()
	s = re.sub(r'\n?\t<!-- FOLGAOT ITENS NOVOS INICIO.*?<!-- FOLGAOT ITENS NOVOS FIM -->', '', s, flags=re.S)
	i = s.rfind('</items>')
	texto = '\n'.join(linhas).encode('latin-1', 'replace').decode('latin-1')
	open(XML, 'w', encoding='latin-1').write(s[:i].rstrip() + '\n' + texto + '\n' + s[i:])
	gravar_equipar(equipar)
	gravar_varinhas(varinhas)
	print('itens novos: %d (%d com nome do Canary); ids do servidor %d a %d' % (
		len(novos), com_nome, novos[0] + DESLOCAMENTO, novos[-1] + DESLOCAMENTO))


if __name__ == '__main__':
	main()
