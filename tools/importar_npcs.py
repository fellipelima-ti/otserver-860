#!/usr/bin/env python3
"""
FolgaOt - traz os NPCs de loja do Canary para as areas do mapa que vieram dele.

Uso (na pasta do servidor, depois de importar o mapa):
  python3 tools/importar_npcs.py <pasta do canary> <Tibia.dat do cliente> --fora-de <nosso mapa antigo.otbm>

- So NPCs com loja (compra/venda). Viram data/npc/<Nome>.xml com o modulo de loja do servidor
  (diga "trade"); a aparencia e a do Canary.
- Itens com o id do nosso servidor; item que o nosso cliente nao desenha fica fora da loja.
- NPC com o mesmo nome de um nosso fica de fora (o nosso continua igual).
- Spawns entre os marcadores "NPCS CANARY" do forgotten-spawn.xml, so em pisos que nao sao do
  nosso mapa antigo (--fora-de).
"""
import argparse
import os
import re
import struct
import sys
import xml.etree.ElementTree as ET
from types import SimpleNamespace  # noqa: F401
from xml.sax.saxutils import quoteattr

sys.path.insert(0, __file__.rsplit('/', 1)[0])
from estender_itens import ler_otb  # noqa: E402
import importar_cidade as ic  # noqa: E402

NPC = 'data/npc'
SPAWN = 'data/world/forgotten-spawn.xml'
MARCA = 'NPCS CANARY'


def campo(txt, nome):
	m = re.search(r'\b%s\s*=\s*(-?\d+)' % nome, txt)
	return int(m.group(1)) if m else 0


def ler_npc(texto):
	m = re.search(r'internalNpcName\s*=\s*"([^"]+)"', texto) or re.search(r'createNpcType\("([^"]+)"', texto)
	if not m:
		return None
	nome = m.group(1)
	o = re.search(r'npcConfig\.outfit\s*=\s*\{(.*?)\}', texto, re.S)
	if not o:
		return None
	roupa = {k: campo(o.group(1), k) for k in ('lookType', 'lookHead', 'lookBody', 'lookLegs', 'lookFeet', 'lookAddons', 'lookTypeEx')}
	s = re.search(r'npcConfig\.shop\s*=\s*\{(.*?)\n\}', texto, re.S)
	if not s:
		return None
	loja = []
	for linha in s.group(1).split('\n'):
		n = re.search(r'itemName\s*=\s*"([^"]+)"', linha)
		c = re.search(r'clientId\s*=\s*(\d+)', linha)
		if not n or not c or 'storageKey' in linha:
			continue
		loja.append((n.group(1), int(c.group(1)), campo(linha, 'buy'), campo(linha, 'sell'), campo(linha, 'count') or campo(linha, 'subType')))
	return nome, roupa, loja


def main():
	ap = argparse.ArgumentParser()
	ap.add_argument('canary')
	ap.add_argument('dat')
	ap.add_argument('--fora-de', required=True)
	a = ap.parse_args()
	with open(a.dat, 'rb') as f:
		max_outfit = struct.unpack('<IHHHH', f.read(12))[2]
	_, _, mapa, _ = ler_otb('data/items/items.otb')

	nossos = set()
	for f in os.listdir(NPC):
		if f.endswith('.xml'):
			t = open(os.path.join(NPC, f), encoding='latin-1').read()
			if 'FolgaOt: NPC do Canary' in t:
				continue
			m = re.search(r'<npc name="([^"]+)"', t)
			if m:
				nossos.add(m.group(1).lower())

	npcs = {}
	pasta = a.canary + '/data-otservbr-global/npc'
	for f in sorted(os.listdir(pasta)):
		if f.endswith('.lua'):
			r = ler_npc(open(os.path.join(pasta, f), encoding='utf-8', errors='replace').read())
			if r:
				npcs[r[0].lower()] = r

	# onde ficam
	spawns = []
	for sp in ET.parse(a.canary + '/data-otservbr-global/world/otservbr-npc.xml').getroot():
		cx, cy, cz = int(sp.get('centerx')), int(sp.get('centery')), int(sp.get('centerz'))
		for n in sp:
			z = int(n.get('z') or cz)
			spawns.append((n.get('name'), cx + int(n.get('x')), cy + int(n.get('y')), z))
	velho = ic.MAPA
	ic.MAPA = a.fora_de
	imp = ic.Importador.__new__(ic.Importador)
	imp.x0, imp.y0, imp.x1, imp.y1 = 0, 0, 65535, 65535
	antigos = imp.nossos_pisos()
	ic.MAPA = velho

	feitos, pulados = {}, {'mesmo nome de um nosso': 0, 'sem aparencia no cliente': 0, 'loja vazia': 0}
	linhas = []
	for nome, x, y, z in spawns:
		r = npcs.get(nome.lower())
		if not r or (x, y, z) in antigos:
			continue
		if nome.lower() in nossos:
			pulados['mesmo nome de um nosso'] += 1
			continue
		original, roupa, loja = r
		if roupa['lookType'] > max_outfit or (not roupa['lookType'] and roupa['lookTypeEx'] not in mapa):
			pulados['sem aparencia no cliente'] += 1
			continue
		if original.lower() not in feitos:
			compra, venda = [], []
			for item, cid, buy, sell, sub in loja:
				sid = mapa.get(cid)
				if not sid or ',' in item or ';' in item:
					continue
				extra = ',%d' % sub if sub else ''
				if buy:
					compra.append('%s,%d,%d%s' % (item, sid, buy, extra))
				if sell:
					venda.append('%s,%d,%d%s' % (item, sid, sell, extra))
			if not compra and not venda:
				pulados['loja vazia'] += 1
				continue
			if roupa['lookType']:
				look = '<look type="%d" head="%d" body="%d" legs="%d" feet="%d" addons="%d" />' % (
					roupa['lookType'], roupa['lookHead'], roupa['lookBody'], roupa['lookLegs'], roupa['lookFeet'], roupa['lookAddons'])
			else:
				look = '<look typeex="%d" />' % mapa[roupa['lookTypeEx']]
			params = [
				('module_shop', '1'),
				('message_greet', 'Ola, |PLAYERNAME|! Diga {trade} para ver o que eu tenho.'),
				('message_farewell', 'Ate mais, |PLAYERNAME|!'),
				('message_walkaway', 'Ate mais, |PLAYERNAME|!'),
				('message_sendtrade', 'Claro, de uma olhada.'),
			]
			if compra:
				params.append(('shop_buyable', ';'.join(compra)))
			if venda:
				params.append(('shop_sellable', ';'.join(venda)))
			xml = ['<?xml version="1.0" encoding="UTF-8"?>',
				'<!-- FolgaOt: NPC do Canary (opentibiabr), gerado por tools/importar_npcs.py -->',
				'<npc name=%s script="default.lua" walkinterval="2000" floorchange="0">' % quoteattr(original),
				'\t<health now="100" max="100" />',
				'\t' + look,
				'\t<parameters>']
			xml += ['\t\t<parameter key="%s" value=%s />' % (k, quoteattr(v)) for k, v in params]
			xml += ['\t</parameters>', '</npc>']
			arq = re.sub(r'[\\/:*?"<>|]', '', original) + '.xml'
			open(os.path.join(NPC, arq), 'w', encoding='latin-1', errors='replace').write('\n'.join(xml) + '\n')
			feitos[original.lower()] = (len(compra), len(venda))
		linhas.append('\t<spawn centerx="%d" centery="%d" centerz="%d" radius="1">\n\t\t<npc name=%s x="0" y="0" z="%d" spawntime="60" />\n\t</spawn>' % (
			x, y, z, quoteattr(original), z))

	s = open(SPAWN, encoding='latin-1').read()
	s = re.sub(r'\n?\t<!-- %s INICIO -->.*?<!-- %s FIM -->' % (MARCA, MARCA), '', s, flags=re.S)
	i = s.rfind('</spawns>')
	s = s[:i].rstrip() + '\n\t<!-- %s INICIO -->\n' % MARCA + '\n'.join(linhas) + '\n\t<!-- %s FIM -->\n' % MARCA + s[i:]
	open(SPAWN, 'w', encoding='latin-1').write(s)
	print('NPCs de loja do Canary: %d (spawns: %d)' % (len(feitos), len(linhas)))
	for k, v in pulados.items():
		print('  fora (%s): %d' % (k, v))


if __name__ == '__main__':
	main()
