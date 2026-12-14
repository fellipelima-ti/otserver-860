#!/usr/bin/env python3
"""
FolgaOt - converte NPCs do Canary (opentibiabr) para o nosso TFS 1.5.

Uso (na pasta do servidor, depois de tools/portar_quests_canary.py):
  python3 tools/converter_npcs_canary.py <pasta do canary> <Tibia.dat do cliente ou pasta data/things/1525> [roupas_vazias.pkl]

- Pega os NPCs do Canary que nao temos (pelo nome e pelo lugar: a ate 3 sqm de um NPC nosso e o mesmo, so com o nome
  traduzido) e cujo lugar no mapa do Canary existe no nosso mapa;
- grava data/npc/<Nome>.xml e data/npc/scripts/canary/<arquivo>.lua: o script do Canary roda pela camada
  data/npc/lib/canary_compat.lua (biblioteca de NPC do Canary num ambiente proprio);
- Storage.X do Canary vira numero: o mesmo das quests portadas (QS em data/scripts/lib/quests_canary_dados.lua) ou um
  numero novo (62000+, guardado em tools/npcs_canary_storages.json para nao mudar entre uma conversao e outra);
- ids de item do cliente viram ids do nosso servidor (loja, addItem, removeItem...);
- poe os NPCs no forgotten-spawn.xml entre os marcadores "NPCS CANARY".
NPC cuja aparencia o nosso cliente nao desenha fica de fora.
"""
import json
import os
import pickle
import re
import struct
import sys
import xml.etree.ElementTree as ET

sys.path.insert(0, __file__.rsplit('/', 1)[0])
from estender_itens import ler_otb  # noqa: E402
from consultar_tiles import ler_tiles, carregar_flags, andavel  # noqa: E402

DADOS = 'data/scripts/lib/quests_canary_dados.lua'
STORAGES = 'tools/npcs_canary_storages.json'
SPAWN = 'data/world/forgotten-spawn.xml'
MAPA = 'data/world/forgotten.otbm'
BASE_NOVOS = 62000
# dependem de coisas do Canary que nao temos (TOWNS_LIST, arquivos extras, tabelas de itens do Dawnport)
PULAR = {'alesar', 'captain dreadnought', 'oressa', 'towncryer', 'charos'}

CONTEXTOS = [
	r'getItemById\(\s*', r'Game\.createItem\(\s*', r':createItem\(\s*', r'transform\(\s*', r':removeItem\(\s*',
	r'itemid\s*==\s*', r'itemid\s*~=\s*', r'getItemCount\(\s*', r'addItem\(\s*', r'getItemName\(\s*', r'ItemType\(\s*',
	r'clientId\s*=\s*', r'itemId\s*=\s*', r'itemid\s*=\s*', r'removeItem\(\s*', r'doPlayerAddItem\(\s*[^,]+,\s*',
	r'getItemCountById\(\s*', r'hasItem\(\s*',
]


def nossos_npcs():
	nomes = set()
	for f in os.listdir('data/npc'):
		if f.endswith('.xml'):
			t = open('data/npc/' + f, encoding='latin-1', errors='replace').read()
			if 'tools/converter_npcs_canary.py' in t:
				continue  # convertido antes (roda de novo)
			m = re.search(r'<npc\s+name="([^"]+)"', t)
			nomes.add((m.group(1) if m else f[:-4]).lower())
	return nomes


def outfits_por_nome(corpo):
	"""player:addOutfit("Revenant") do Canary: o nosso addOutfit recebe o lookType -> os dois (feminino e masculino)
	do data/XML/outfits.xml com esse nome."""
	xml = open('data/XML/outfits.xml', encoding='utf-8').read()

	def troca(m):
		tipos = re.findall(r'<outfit type="\d" looktype="(\d+)" name="%s"' % re.escape(m.group(2)), xml)
		if not tipos:
			print('AVISO: outfit "%s" nao existe no outfits.xml' % m.group(2))
			return m.group(0)
		return ' '.join('%s:addOutfit(%s)' % (m.group(1), t) for t in tipos)
	return re.sub(r'(\w+):addOutfit\("([^"]+)"\)', troca, corpo)


def main():
	canary, dat = sys.argv[1], sys.argv[2]
	vazias = pickle.load(open(sys.argv[3], 'rb')) if len(sys.argv) > 3 else set()
	if os.path.isdir(dat):  # pasta dos graficos do Tibia 15 (data/things/1525)
		import importlib.util
		spec = importlib.util.spec_from_file_location('im', os.path.join(os.path.dirname(os.path.abspath(__file__)), 'importar_monstros.py'))
		im = importlib.util.module_from_spec(spec)
		spec.loader.exec_module(im)
		max_outfit = im.max_roupa(dat)
	else:
		with open(dat, 'rb') as f:
			max_outfit = struct.unpack('<IHHHH', f.read(12))[2]
	_, _, c2s, _ = ler_otb('data/items/items.otb')

	def conv(n):
		return c2s.get(int(n), int(n))

	qs = dict((k, int(v)) for k, v in re.findall(r'\["([^"]+)"\] = (\d+),', open(DADOS, encoding='latin-1').read().split('QS = {')[1]))
	novos = json.load(open(STORAGES)) if os.path.exists(STORAGES) else {}

	def storage(nome):
		if nome in qs:
			return str(qs[nome])
		if nome not in novos:
			novos[nome] = BASE_NOVOS + len(novos)
		return str(novos[nome])

	base = canary + '/data-otservbr-global/npc'
	arquivos = {}
	for f in sorted(os.listdir(base)):
		if f.endswith('.lua'):
			t = open(os.path.join(base, f), encoding='utf-8', errors='replace').read()
			m = re.search(r'internalNpcName\s*=\s*"([^"]+)"', t)
			if m:
				arquivos[m.group(1).lower()] = (m.group(1), f, t)
	posicoes = {}
	for s in ET.parse(canary + '/data-otservbr-global/world/otservbr-npc.xml').getroot():
		for n in s:
			nome = n.get('name', '').lower()
			pos = (int(s.get('centerx')) + int(n.get('x')), int(s.get('centery')) + int(n.get('y')), int(n.get('z') or s.get('centerz')))
			posicoes.setdefault(nome, []).append(pos)

	ja = nossos_npcs()
	# os nossos NPCs foram renomeados (portugues): o mesmo NPC do Canary nasce a ate 3 sqm de um nosso -> fica de fora
	sp_txt = open(SPAWN, encoding='latin-1').read()
	sp_txt = re.sub(r'<!-- NPCS CANARY INICIO -->.*?<!-- NPCS CANARY FIM -->', '', sp_txt, flags=re.S)
	perto_nosso = {}
	for m in re.finditer(r'<spawn centerx="(\d+)" centery="(\d+)" centerz="(\d+)"[^>]*>(.*?)</spawn>', sp_txt, re.S):
		cx, cy = int(m.group(1)), int(m.group(2))
		for linha in re.findall(r'[ \t]*<npc [^>]*/>\n?', m.group(4)):
			nx = cx + int(re.search(r' x="(-?\d+)"', linha).group(1))
			ny = cy + int(re.search(r' y="(-?\d+)"', linha).group(1))
			nz = int(re.search(r' z="(\d+)"', linha).group(1))
			for dx in range(-3, 4):
				for dy in range(-3, 4):
					perto_nosso.setdefault((nx + dx, ny + dy, nz), linha)
	# NPC de quest portada (usa as mesmas storages dos scripts da quest): o do Canary substitui o nosso naquele lugar,
	# senao a quest nao reconhece o que o jogador fez
	qs_nomes = set(qs)
	trocados = set()
	candidatos = {k: v for k, v in arquivos.items() if k not in ja and k in posicoes and k not in PULAR}
	tiles = ler_tiles(MAPA, {p for k in candidatos for p in posicoes[k]})
	flags = carregar_flags('data/items/items.otb')
	os.makedirs('data/npc/scripts/canary', exist_ok=True)
	feitos, sem_visual, spawns = [], [], []
	for k, (nome, arq, t) in sorted(candidatos.items()):
		de_quest = bool(set(re.findall(r'(?:Storage|GlobalStorage)\.[A-Za-z0-9_.]+', t)) & qs_nomes)
		lugares = [p for p in posicoes[k] if p in tiles and andavel(tiles[p], flags) and (de_quest or p not in perto_nosso)]
		if de_quest:
			for p in lugares:
				if p in perto_nosso:
					trocados.add(perto_nosso[p])
		if not lugares:
			continue
		lt = re.search(r'lookType\s*=\s*(\d+)', t)
		ex = re.search(r'lookTypeEx\s*=\s*(\d+)', t)
		look = int(lt.group(1)) if lt else 0
		if look and (look > max_outfit or look in vazias):
			sem_visual.append(nome)
			continue
		if not look and not ex:
			sem_visual.append(nome)
			continue
		cores = {c: int(v) for c, v in re.findall(r'look(Head|Body|Legs|Feet|Addons)\s*=\s*(\d+)', t)}
		wi = re.search(r'walkInterval\s*=\s*(\d+)', t)

		s = re.sub(r'\\z\s*', '', t)  # "\z" (Lua 5.2) continua a string na linha de baixo: o nosso Lua 5.1 nao tem
		for ctx in CONTEXTOS:
			s = re.sub('(' + ctx + r')(\{\s*)?((?:\d+\s*,\s*)*\d+)', lambda m: m.group(1) + (m.group(2) or '') + re.sub(r'\d+', lambda n: str(conv(n.group(0))), m.group(3)), s)
		s = re.sub(r'\b(?:Storage|GlobalStorage)\.[A-Za-z0-9_.]+', lambda m: storage(m.group(0)), s)
		s = s.replace('logger.error(', 'print(').replace('logger.info(', 'print(').replace('logger.warn(', 'print(').replace('logger.debug(', '(function() end)(')
		corpo = ('-- FolgaOt: NPC do Canary (opentibiabr) convertido por tools/converter_npcs_canary.py\n'
			'-- roda pela camada data/npc/lib/canary_compat.lua\n'
			'if not CanaryNpc then dofile("data/npc/lib/canary_compat.lua") end\n'
			'local ambiente = CanaryNpc.ambiente()\n'
			'local corpo = function()\n' + s + '\nend\n'
			'setfenv(corpo, ambiente)\n'
			'local ok, erro = pcall(corpo)\n'
			'if not ok then print("[NPC Canary] ' + nome.replace('"', '') + ': " .. tostring(erro)) end\n'
			'CanaryNpc.ligar(ambiente)\n')
		destino = 'data/npc/scripts/canary/' + arq
		corpo = outfits_por_nome(corpo)
		open(destino, 'w', encoding='latin-1', errors='replace').write(corpo)
		look_xml = ('type="%d" head="%d" body="%d" legs="%d" feet="%d" addons="%d"' % (look, cores.get('Head', 0), cores.get('Body', 0),
			cores.get('Legs', 0), cores.get('Feet', 0), cores.get('Addons', 0))) if look else 'typeex="%d"' % conv(ex.group(1))
		xml = ('<?xml version="1.0" encoding="UTF-8"?>\n<!-- FolgaOt: NPC do Canary (tools/converter_npcs_canary.py) -->\n'
			'<npc name="%s" script="canary/%s" walkinterval="%d" floorchange="0">\n\t<health now="100" max="100" />\n\t<look %s />\n</npc>\n'
			% (nome.replace('"', '&quot;'), arq, int(wi.group(1)) if wi else 2000, look_xml))
		open('data/npc/%s.xml' % nome, 'w', encoding='utf-8').write(xml)
		feitos.append(nome)
		for p in lugares:
			spawns.append('\t<spawn centerx="%d" centery="%d" centerz="%d" radius="2">\n\t\t<npc name="%s" x="0" y="0" z="%d" spawntime="60" />\n\t</spawn>'
				% (p[0], p[1], p[2], nome.replace('"', '&quot;'), p[2]))

	json.dump(novos, open(STORAGES, 'w'), indent=0, sort_keys=True)
	sp = open(SPAWN, encoding='latin-1').read()
	sp = re.sub(r'\n?\t<!-- NPCS CANARY INICIO -->.*?<!-- NPCS CANARY FIM -->', '', sp, flags=re.S)
	for bloco in trocados:
		sp = sp.replace(bloco, '', 1)
	i = sp.rfind('</spawns>')
	sp = sp[:i].rstrip() + '\n\t<!-- NPCS CANARY INICIO -->\n' + '\n'.join(spawns) + '\n\t<!-- NPCS CANARY FIM -->\n' + sp[i:]
	open(SPAWN, 'w', encoding='latin-1').write(sp)
	print('NPCs convertidos: %d (spawns %d); NPCs nossos trocados pelo de quest do Canary: %d; sem aparencia no cliente: %d; storages novos: %d' % (len(feitos), len(spawns), len(trocados), len(sem_visual), len(novos)))


if __name__ == '__main__':
	main()
