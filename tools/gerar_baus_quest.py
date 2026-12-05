#!/usr/bin/env python3
"""
FolgaOt - baus de quest do Tibia atual (tabela do Canary) para o nosso servidor.

Uso (na pasta do servidor):
  python3 tools/gerar_baus_quest.py <pasta do canary>

Le data-otservbr-global/startup/tables/chest.lua do Canary (posicao, recompensa e storage de cada bau),
fica so com os baus cujo piso existe no nosso mapa, troca os ids de item (cliente -> servidor) e grava
data/lib/core/helblazer_baus.lua. O servidor (data/scripts/helblazer/baus_quest.lua) poe o action id
nesses baus ao ligar (e cria o bau se o nosso mapa nao tiver um ali).
Baus que dividem o mesmo storage sao "escolha um" (como no Tibia).
"""
import json
import os
import re
import subprocess
import sys
import tempfile

sys.path.insert(0, __file__.rsplit('/', 1)[0])
from estender_itens import ler_otb  # noqa: E402
from consultar_tiles import ler_tiles  # noqa: E402

SAIDA = 'data/lib/core/helblazer_baus.lua'
MAPA = 'data/world/forgotten.otbm'
STORAGE_BASE = 49000
BAU_PADRAO = 1740

DUMP = r'''
local function proxy(path)
	return setmetatable({}, {__index = function(t, k) return proxy(path .. "." .. k) end, __tostring = function() return path end})
end
Storage = proxy("Storage")
setmetatable(_G, {__index = function(t, k) return proxy(k) end})
dofile(arg[1])
local function ser(v)
	local t = type(v)
	if t == "number" or t == "boolean" then return tostring(v)
	elseif t == "string" then return string.format("%q", v)
	elseif t == "table" then
		local mt = getmetatable(v)
		if mt and mt.__tostring then return string.format("%q", "STORAGE:" .. tostring(v)) end
		local parts = {}
		if #v > 0 then
			for i = 1, #v do parts[#parts + 1] = ser(v[i]) end
			return "[" .. table.concat(parts, ",") .. "]"
		end
		for k, x in pairs(v) do parts[#parts + 1] = string.format("%q", tostring(k)) .. ":" .. ser(x) end
		return "{" .. table.concat(parts, ",") .. "}"
	end
	return "null"
end
local f = io.open(arg[2], "w")
f:write('{"unique":' .. ser(ChestUnique) .. ',"action":' .. ser(ChestAction) .. '}')
f:close()
'''


NOMES = {
	'adoreduh': 'Adoreduh', 'bananafree': 'Banana Quest', 'bananapremium': 'Banana Quest', 'barbarianaxe': 'Barbarian Axe',
	'battleaxe': 'Battle Axe', 'bear Chest': 'Bear Room', 'behemothquest': 'Behemoth Quest', 'bloodherb': 'Blood Herb',
	'circleroom': 'Circle Room', 'combatknife': 'Combat Knife', 'crusaderhelmet': 'Crusader Helmet', 'crystalwand': 'Crystal Wand',
	'darkarmor': 'Dark Armor', 'deadarcher': 'Dead Archer', 'deeperfibula': 'Deeper Fibula', 'demonaring': 'Demona Ring',
	'desert': 'Desert Dungeon', 'devilhemet': 'Devil Helmet', 'doublehero': 'Double Hero', 'doublet': 'Doublet',
	'draconia': 'Draconia', 'dragoncorpse': 'Dragon Corpse', 'edrongoblin': 'Edron Goblin', 'explorerbrooch': 'Explorer Brooch',
	'fanfare': 'Fanfare', 'fireaxe': 'Fire Axe', 'geomancer': 'Geomancer', 'ghoulroom': 'Ghoul Room', 'goblintemple': 'Goblin Temple',
	'griffinshield': 'Griffin Shield', 'heavenblossom': 'Heaven Blossom', 'honeyflower': 'Honey Flower', 'ironhamer': 'Iron Hammer',
	'ironhelmet': 'Iron Helmet', 'ironore': 'Iron Ore', 'isleofthemists': 'Isle of the Mists', 'katanacorpse': 'Katana',
	'key Action': 'Chave', 'legiondawnport': 'Dawnport', 'lifering': 'Life Ring', 'lighthouse': 'Lighthouse', 'longsword': 'Longsword',
	'madmageroom': 'Mad Mage Room', 'minohell': 'Minotaur Hell', 'minotaurleatherquest': 'Minotaur Leather',
	'mintwallincyclops': 'Mint Wall', 'naginata': 'Naginata', 'noblearmor': 'Noble Armor', 'orcfortress': 'Orc Fortress',
	'orcshaman': 'Orc Shaman', 'ornamentedshield': 'Ornamented Shield', 'panpipe': 'Panpipe', 'platearmor': 'Plate Armor',
	'poisondaggers': 'Poison Daggers', 'powerbolt': 'Power Bolt', 'powerring': 'Power Ring', 'present Box': 'Present Box',
	'purpletome': 'Purple Tome', 'ringquest': 'Ring Quest', 'scalearmor': 'Scale Armor', 'shamantreasure': 'Shaman Treasure',
	'shortswordbook': 'Short Sword', 'silveramulet': 'Silver Amulet', 'silverbrooch': 'Silver Brooch', 'sixrubies': 'Six Rubies',
	'spikesword': 'Spike Sword', 'stealhring': 'Stealth Ring', 'steelhelmet': 'Steel Helmet', 'throwingstar': 'Throwing Star',
	'timering': 'Time Ring', 'triangletower': 'Triangle Tower', 'trollcave': 'Troll Cave', 'vampireshield': 'Vampire Shield',
	'weddingring': 'Wedding Ring', 'Rookgaard05Brown Mushrooms': 'Brown Mushrooms', 'Shardsof Ancient Winters': 'Shards of Ancient Winters',
	'What AFoolish Quest': 'What a Foolish Quest', 'Painting Of AGirl Quest': 'Painting of a Girl', 'To Outfox AFox Quest': 'To Outfox a Fox',
}


def nome_quest(chave):
	"""Storage.Quest.U6_4.BerserkerTreasure.Rewards.WhitePearls -> Berserker Treasure"""
	if chave.startswith('Storage.Quest.Key.'):
		return 'Chave'
	n = _nome_quest(chave)
	return NOMES.get(n, n)


def _nome_quest(chave):
	partes = [p for p in chave.split('.') if p not in ('Storage', 'Quest', 'Rewards', 'Reward', 'Key', 'Bosses')
		and not re.match(r'^(U\d|PreU|ID\d)', p)]
	nome = partes[0] if partes else chave
	if nome.startswith('KV:'):
		nome = nome[3:]
	nome = re.sub(r'(\d+)$', '', nome)
	return re.sub(r'(?<=[a-z])(?=[A-Z])', ' ', nome).strip() or 'Quest'


def main():
	canary = sys.argv[1]
	with tempfile.TemporaryDirectory() as tmp:
		lua, js = os.path.join(tmp, 'd.lua'), os.path.join(tmp, 'c.json')
		open(lua, 'w').write(DUMP)
		subprocess.run(['lua5.1', lua, canary + '/data-otservbr-global/startup/tables/chest.lua', js], check=True)
		d = json.load(open(js))
	_, _, c2s, _ = ler_otb('data/items/items.otb')

	entradas = []
	for tab in (d['unique'], d['action']):
		for _, v in sorted(tab.items(), key=lambda kv: int(kv[0])):
			if not (v.get('reward') or v.get('randomReward')):
				continue
			ps = v['itemPos'] if isinstance(v['itemPos'], list) else [v['itemPos']]
			for p in ps:
				entradas.append(((p['x'], p['y'], p['z']), v))
	pisos = ler_tiles(MAPA, {e[0] for e in entradas})

	storages, linhas, sem_item = {}, [], set()
	for pos, v in entradas:
		if not pisos.get(pos):
			continue
		if v.get('useKV'):
			chave = 'KV:' + v['questName']
		elif v.get('storage'):
			chave = v['storage'].replace('STORAGE:', '')
		else:
			chave = 'POS:%d,%d,%d' % pos
		if chave not in storages:
			storages[chave] = STORAGE_BASE + len(storages)
		chave_acao = None
		if v.get('isKey'):
			m = re.search(r'ID(\d+)$', chave)
			chave_acao = int(m.group(1)) if m else None
		elif v.get('keyAction'):
			m = re.search(r'ID(\d+)$', v['keyAction'])
			chave_acao = int(m.group(1)) if m else None

		def conv(lista):
			out = []
			for r in lista:
				if not isinstance(r, list) or not r:
					continue
				sid = c2s.get(r[0])
				if not sid:
					sem_item.add(r[0])
					continue
				out.append('{%d, %d}' % (sid, r[1] if len(r) > 1 else 1))
			return out
		premio = conv(v.get('reward', []))
		sorteio = conv(v.get('randomReward', []))
		if not premio and not sorteio:
			continue
		bau = c2s.get(v.get('itemId')) or BAU_PADRAO
		campos = ['pos = Position(%d, %d, %d)' % pos, 'bau = %d' % bau, 'storage = %d' % storages[chave],
			'quest = "%s"' % nome_quest(chave)]
		if premio:
			campos.append('premio = {%s}' % ', '.join(premio))
		if sorteio:
			campos.append('sorteio = {%s}' % ', '.join(sorteio))
		if v.get('time'):
			campos.append('horas = %d' % v['time'])
		if v.get('container') and c2s.get(v['container']):
			campos.append('recipiente = %d' % c2s[v['container']])
		if chave_acao:
			campos.append('chave = %d' % chave_acao)
		linhas.append('\t{%s},' % ', '.join(campos))

	with open(SAIDA, 'w', encoding='latin-1') as f:
		f.write('-- FolgaOt: baus de quest do Tibia atual (gerado por tools/gerar_baus_quest.py a partir do Canary)\n')
		f.write('-- Script: data/scripts/helblazer/baus_quest.lua. Mesmo storage = escolha um.\n')
		f.write('HELBLAZER_BAUS = {\n' + '\n'.join(linhas) + '\n}\n')
	print('baus: %d (de %d no Canary); storages: %d; itens sem id no servidor: %s' % (
		len(linhas), len(entradas), len(storages), sorted(sem_item) or 'nenhum'))


if __name__ == '__main__':
	main()
