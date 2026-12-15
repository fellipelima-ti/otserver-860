#!/usr/bin/env python3
"""
FolgaOt - porta scripts de quest do Canary (opentibiabr) para o nosso servidor.

Uso (na pasta do servidor):
  python3 tools/portar_quests_canary.py <pasta do canary>

Para cada quest de QUESTS, copia os scripts para data/scripts/quests_canary/<quest>/ e converte:
  - ids de item do cliente (Canary) para os do nosso servidor, nos lugares onde o script usa id de item;
  - Storage.X / GlobalStorage.X / Game.get|setStorageValue("x") para numeros nossos (49400+, QS[...]);
  - :uid(n) / :aid(n) / Action:position(p) -> QC.uid_A/QC.aid_M/... : o servidor poe um action id nosso
    no item certo de cada posicao ao ligar (as posicoes vem das tabelas de inicializacao do Canary);
  - item.uid / item.actionid -> QC.uid_of(item) / QC.aid_of(item) (pela posicao do item).
Gera data/scripts/lib/quests_canary_dados.lua (posicoes, storages) e copia as libs das quests.
Depois de rodar, confira o relatorio: numeros grandes que sobraram podem ser ids de item a converter.
"""
import json
import os
import re
import subprocess
import sys
import tempfile

sys.path.insert(0, __file__.rsplit('/', 1)[0])
from estender_itens import ler_otb  # noqa: E402
from canary_comum import dano_positivo  # noqa: E402

QUESTS = ['the_paradox_tower', 'the_queen_of_the_banshees', 'the_inquisition_quest', 'the_pits_of_inferno_quest',
	'demon_helmet', 'desert_dungeon_quest', 'draconia', 'thais_lighthouse', 'the_ancient_tombs', 'dreamers_challenge_quest',
	'demon_oak', 'koshei_the_deathless_quest', 'the_hidden_city_of_beregar', 'raging_mage_tower', 'the_secret_library_quest',
	'the_great_dragon_hunt_quest', 'elemental_spheres', 'barbarian_test', 'the_thieves_guild_quest',
	'ferumbras_ascension', 'heart_of_destruction', 'cults_of_tibia', 'the_dream_courts_quest', 'forgotten_knowledge',
	'grave_danger_quest', 'dangerous_depth', 'feaster_of_souls', 'kilmaresh_quest', 'the_first_dragon', 'wrath_of_the_emperor',
	'lions_rock', 'svargrond_arena', 'the_cursed_crystal', 'the_order_of_lion',
	# quarta leva
	'a_pirates_tail', 'adventures_of_galthen', 'too_hot_to_handle_quest', 'no_rest_for_the_wicked', 'behemoth', 'devil_helmet', 'edron_rope', 'giant_smithhammer', 'mysterious_ornate', 'triangle_tower_quest', 'white_pearl', 'waterfall', 'deeper_fibula', 'alawars_vault', 'assassin_outfit', 'thais_quest', 'the_ape_city', 'hidden_threats', 'liquid_black', 'oramond', 'roshamuul_quest', 'their_masters_voice', 'the_outlaw_camp', 'the_ice_islands_quest', 'the_shattered_isles_quest', 'grimvale', 'hero_of_rathleton', 'dark_trails', 'secret_service', 'chayenne_realm', 'children_of_the_revolution', 'unnatural_selection', 'what_a_foolish_quest', 'bigfoot_burden', 'the_new_frontier', 'in_service_of_yalahar', 'the_gravedigger_of_drefia', 'tinder_box_quest_chyllfroest', 'to_blind_the_enemy_quest', 'tower_defence_quest', 'troll_sabotage', 'sea_of_light', 'spirit_hunters', 'the_lost_brother', 'hot_cuisine', 'rottin_wood_and_married_men', 'the_tainted_soul', 'extension_mota', 'fathers_burden', 'formogar_mine_hoist', 'mintwallin_quest', 'parchment_room', 'druid_outfits_quest', 'hunter_outfits_quest', 'krailos', 'the_travelling_trader', 'tibia_tales', 'the_explorer_society', 'the_postman_missions_quest', 'an_uneasy_alliance', 'the_djinn_war_quest']  # rotten_blood_quest: os bosses nao tem desenho no nosso cliente
LIBS = ['the_queen_of_the_banshees.lua', 'demon_oak.lua', 'svargrond_arena.lua', 'the_cursed_crystal.lua', 'bigfoot_burden.lua', 'killing_in_the_name_of.lua']
# fora: soul_war, cradle_of_monsters, threatened_dreams, the_hunt_for_the_sea_serpent e primal_ordeal_quest (dependem de zonas, KV e taints do Canary)
PULAR = {'movements_deepling_bosses.lua', 'actions_rewards.lua', 'globalevents_the_dream_courts.lua', 'actions_portal_brain_head.lua', 'movements_vortex.lua'}  # baus da Inquisition no sistema de baus; os outros dependem de mapa extra, zonas ou config do Canary
SAIDA = 'data/scripts/quests_canary'
START = 0xFE
# ajustes a mao depois da conversao: ids que o regex nao pega, alavancas que no nosso mapa sao outras
# e pre-requisitos que dependem de conversas com NPC que nao temos (ficam liberados)
AJUSTES = {
	# a pedra-ima comparava com o id de cliente (19207/19216) e nao com o do servidor
	'spike_tasks/actions_lode_stone.lua': [('if itemId == 19207 then', 'if itemId == 39207 then -- FolgaOt: o Canary comparava com o id de cliente (19207)'), ('elseif itemId == 19216 then', 'elseif itemId == 39216 then')],
	# Killing in the Name of: as bases do Canary batiam nos storages dos nossos baus (49000+); a classe Set esta em data/scripts/lib/extra_canary.lua
	'lib/killing_in_the_name_of.lua': [('QUESTSTORAGE_BASE = 1500', 'QUESTSTORAGE_BASE = 102700'), ('JOIN_STOR = 100157', 'JOIN_STOR = 103000'),
		('KILLSSTORAGE_BASE = 65000', 'KILLSSTORAGE_BASE = 102800'), ('REPEATSTORAGE_BASE = 48950', 'REPEATSTORAGE_BASE = 102900'), ('POINTSSTORAGE = 2500', 'POINTSSTORAGE = 102999')],
	# poca e corpo do Tibia mais novo que o nosso cliente nao tem
	'cradle_of_monsters/the_monster_fight.lua': [('local puddleId = 42075', 'local puddleId = 11766 -- FolgaOt: a poca do Canary (42075) nao existe no nosso cliente: acid'), ('\t\t\tlocal item = Game.createItem(puddleId, 1, position)\n\t\t\titem:decay()', '\t\t\tGame.createItem(puddleId, 1, position)\n\t\t\t-- FolgaOt: o acid nao some sozinho como a poca do Canary\n\t\t\taddEvent(function(p) local t = Tile(p) local i = t and t:getItemById(puddleId) if i then i:remove() end end, 30000, Position(position.x, position.y, position.z))'), ('tile:getItemById(39949)', 'tile:getItemById(6028)')],
	# GlobalEvent.onPeriodChange nao existe aqui (data/scripts/lib/extra_canary.lua: CanaryPeriodChange)
	'threatened_dreams/event_raven_herb_bush.lua': [('GlobalEvent("createRavenHerb")', 'CanaryPeriodChange("createRavenHerb")')],
	'the_queen_of_the_banshees/movement-1-first_seal_close_mw.lua': [('1497, leverPosition, 2773, 27260', '1497, leverPosition, 1946, 1945')],
	'the_queen_of_the_banshees/action-1-first_seal_lever.lua': [('wall.position, 2129', 'wall.position, 1497'), ('itemid == 47260', 'itemid == 1945'), ('transform(52400)', 'transform(1945)')],
	'the_pits_of_inferno_quest/actions_ladder_levers.lua': [('{ 4797, 4799 }', '{ 4808, 4810 }')],
	'the_paradox_tower/movement_strange_carvings_in _the_southeast.lua': [('item:getId() == 599', 'item:getId() == 474')],
	'the_paradox_tower/move_let_the _quest.lua': [('item:getId() == 599', 'item:getId() == 474')],
	'the_paradox_tower/action_third_floor_lever.lua': [('itemid == 10044', 'itemid == 1945'), ('transform(10045)', 'transform(1946)'), ('transform(10044)', 'transform(1945)'), ('itemid == 10045', 'itemid == 1946')],
	'the_inquisition_quest/movements_entrance.lua': [(' and player:getStorageValue(QS["Storage.Quest.U8_2.TheInquisitionQuest.Questline"]) >= 20', '')],
	'the_inquisition_quest/actions_ungreez_door.lua': [('player:getStorageValue(QS["Storage.Quest.U8_2.TheInquisitionQuest.Questline"]) == 18', 'true')],
	'the_inquisition_quest/actions_vampire_hunt.lua': [('player:getStorageValue(QS["Storage.Quest.U8_2.TheInquisitionQuest.Questline"]) == 8', 'player:getStorageValue(QS["Storage.Quest.U8_2.TheInquisitionQuest.Questline"]) < 9'), ('"The Weakened Count"', '"The Count"')],
	'the_pits_of_inferno_quest/movements_pumin_teleport.lua': [('player:getStorageValue(QS["Storage.Quest.U7_9.ThePitsOfInferno.ThronePumin"]) >= 9', 'true')],
	'the_pits_of_inferno_quest/movements_throne.lua': [('if player:getStorageValue(throne.storage) == 9 then', 'if player:getStorageValue(throne.storage) < 10 then')],
	# Warzones 1 a 6 (Bigfoot's Burden e Dangerous Depths): ids de item que a conversao nao pega, eventos com action id cru e transform de portal
	'bigfoot_burden/actions_matchmaker.lua': [('\tif target.itemid < 15809 and target.itemid > 15815 then', '\tif target.itemid < 35809 and target.itemid > 35815 then')],
	'bigfoot_burden/actions_mushroom.lua': [('\tlocal spore = Game.createItem(math.random(15705, 15708), 1, toPosition)', '\tlocal spore = Game.createItem(math.random(35705, 35708), 1, toPosition)')],
	'bigfoot_burden/actions_spores.lua': [('\t[15817] = 15705,\n\t[15818] = 15706,\n\t[15819] = 15707,\n\t[15820] = 15708,', '\t[35817] = 35705,\n\t[35818] = 35706,\n\t[35819] = 35707,\n\t[35820] = 35708,')],
	'bigfoot_burden/creaturescripts_parasite.lua': [('\t\tif not item then', '\t\tif not crystal then -- FolgaOt: o Canary testava "item" (nil) e duplicava a parede'), ('\tif config.wall < 16171 and config.wall >= 16169 then', '\tif config.wall < 36171 and config.wall >= 36169 then'), ('\telseif config.wall == 16171 then', '\telseif config.wall == 36171 then'), ('\t\tconfig.wall = 16169', '\t\tconfig.wall = 36169')],
	'bigfoot_burden/creaturescripts_versperoth_kill.lua': [('\tlocal id = (open and 16172 or 1949)', '\tlocal id = (open and 36172 or 1387)')],
	'bigfoot_burden/movements_task_shooting.lua': [('\tGame.createItem(math.random(15710, 15711), 1, position)', '\tGame.createItem(math.random(35710, 35711), 1, position)')],
	'bigfoot_burden/movements_warzone_boss.lua': [('\tlocal warzone = warzoneConfig[item:getActionId()]', '\t-- FolgaOt: 45700/45702 vem crus dos teleports criados na hora; 45701 e o action id remapeado do mapa (QC)\n\tlocal aid = item:getActionId()\n\tif QC_POS and QC_POS["aid:45701"] and aid == QC_POS["aid:45701"].aid then\n\t\taid = 45701\n\tend\n\tlocal warzone = warzoneConfig[aid]'), ('QC.aid_M(warzoneBoss, 45700, 45701, 45702)', 'QC.aid_M(warzoneBoss, 45701)\nwarzoneBoss:aid(45700, 45702)')],
	'dangerous_depth/actions_crude_lava_pump.lua': [('\t[27500] = 27502,', '\t[47500] = 47502,')],
	'dangerous_depth/actions_crude_lava_pump_achievements.lua': [('\t[27500] = 27502,', '\t[47500] = 47502,')],
	'dangerous_depth/actions_lever_barrel.lua': [('\t[2772] = 2773,\n\t[2773] = 2772,', '\t[1945] = 1946,\n\t[1946] = 1945,'), ('\tif item:getId() == 2772 then', '\tif item:getId() == 1945 then')],
	'dangerous_depth/actions_warzone_crystals.lua': [('\t[27503] = 1, -- Large Crystal\n\t[27505] = 5, -- Medium Crystal\n\t[14831] = 5, -- Medium Crystal\n\t[28705] = 7, -- Small Crystal', '\t[47503] = 1, -- Large Crystal\n\t[47505] = 5, -- Medium Crystal\n\t[34831] = 5, -- Medium Crystal\n\t[48705] = 7, -- Small Crystal'), ('\tlocal itemId = chance <= crystalChance and 20131 or 27509', '\tlocal itemId = chance <= crystalChance and 40131 or 47509')],
	'dangerous_depth/creaturescripts_bosses_mission_depths.lua': [('local function revert(position, toPosition)', 'local function revert(position, toPosition)\n\t-- FolgaOt: troca removendo e criando (transform entre esses dois portais apagava o item aqui)'), ('\t\tteleport:transform(1387)\n\t\tteleport:setDestination(toPosition)', '\t\tteleport:remove()\n\t\tlocal novo = Game.createItem(1387, 1, position)\n\t\tif novo then\n\t\t\tnovo:setDestination(toPosition)\n\t\tend'), ('\t\tteleport:transform(42761)\n\t\tteleport:setDestination(boss.toPosition)', '\t\tteleport:remove()\n\t\tteleport = Game.createItem(42761, 1, boss.teleportPosition)\n\t\tif teleport then\n\t\t\tteleport:setDestination(boss.toPosition)\n\t\tend')],
	'dangerous_depth/movements_boss_entrance.lua': [('QC.aid_M(bossEntrance, 57243)', 'bossEntrance:aid(57243) -- FolgaOt: os teleports das Warzones 4 a 6 sao criados na hora com esse id cru')],
	'lib/bigfoot_burden.lua': [('wall = 16169,', 'wall = 36169,')],
}
DADOS = 'data/scripts/lib/quests_canary_dados.lua'
STORAGE_BASE = 49400
AID_BASE = 43000

DUMP = r'''
local function proxy(path)
	return setmetatable({}, {__index = function(t, k) return proxy(path .. "." .. k) end, __tostring = function() return path end})
end
Storage = proxy("Storage")
setmetatable(_G, {__index = function(t, k) return proxy(k) end})
local base = arg[1]
for _, f in ipairs({"lever", "tile", "teleport", "item", "teleport_item", "door_quest", "door_key", "door_level", "corpse", "chest"}) do
	dofile(base .. "/" .. f .. ".lua")
end
local function ser(v)
	local t = type(v)
	if t == "number" or t == "boolean" then return tostring(v)
	elseif t == "string" then return string.format("%q", v)
	elseif t == "table" then
		local mt = getmetatable(v)
		if mt and mt.__tostring then return string.format("%q", "S:" .. tostring(v)) end
		local parts = {}
		if #v > 0 then for i = 1, #v do parts[#parts + 1] = ser(v[i]) end return "[" .. table.concat(parts, ",") .. "]" end
		for k, x in pairs(v) do parts[#parts + 1] = string.format("%q", tostring(k)) .. ":" .. ser(x) end
		return "{" .. table.concat(parts, ",") .. "}"
	end
	return "null"
end
local out = {}
for _, n in ipairs({"LeverAction", "LeverUnique", "TileAction", "TileUnique", "TeleportAction", "TeleportUnique", "ItemAction", "ItemUnique", "TeleportItemAction", "TeleportItemUnique", "QuestDoorAction", "QuestDoorUnique", "KeyDoorAction", "LevelDoorAction", "CorpseAction", "CorpseUnique", "ChestUnique"}) do
	local v = rawget(_G, n)
	if type(v) == "table" and not getmetatable(v) then out[#out + 1] = string.format("%q", n) .. ":" .. ser(v) end
end
local f = io.open(arg[2], "w") f:write("{" .. table.concat(out, ",") .. "}") f:close()
'''

# lugares onde o numero e id de item
CONTEXTOS = [
	r'getItemById\(\s*', r'Game\.createItem\(\s*', r':createItem\(\s*', r'transform\(\s*', r'hasItem\(\s*',
	r'transformItem\(\s*', r'itemid\s*==\s*', r'itemid\s*~=\s*', r'getItemCount\(\s*', r'addItem\(\s*', r'getItemName\(\s*',
	r'ItemType\(\s*', r'(?:Id|Ids|wallDown|wallUp|itemId|pearlId|campfireId)\s*=\s*', r'\bid\(\s*',
	# achados na varredura de ids (tabelas de habitat/recompensa e comparacoes com getId())
	r'getId\(\)\s*[=~]=\s*', r'(?<![\w])(?:itemid|itemID|ItemId|item)\s*=\s*', r'getItemCountById\(\s*', r'removeItem\(\s*',
]


def carregar_posicoes(canary):
	with tempfile.TemporaryDirectory() as tmp:
		lua, js = os.path.join(tmp, 'd.lua'), os.path.join(tmp, 't.json')
		open(lua, 'w').write(DUMP)
		subprocess.run(['lua5.1', lua, canary + '/data-otservbr-global/startup/tables', js], check=True)
		d = json.load(open(js))
	idx = {}
	for tab, v in d.items():
		if not isinstance(v, dict):
			continue
		kind = 'aid' if 'Action' in tab else 'uid'
		for k, e in v.items():
			if not k.lstrip('-').isdigit():
				continue
			ps = e.get('itemPos') or e.get('position')
			if isinstance(ps, dict):
				ps = [ps]
			for p in ps or []:
				if isinstance(p, dict) and 'x' in p:
					idx.setdefault('%s:%d' % (kind, int(k)), []).append(((p['x'], p['y'], p['z']), e.get('itemId') or 0))
	return idx


def ids_no_mapa(caminho, procurados):
	"""Posicoes dos itens com action/unique id do mapa do Canary (ids que nao estao nas tabelas de inicializacao)."""
	import struct
	import auditar_mapa as A
	d = open(caminho, 'rb').read()
	achados = {}
	p = 6
	_, p = A.props(d, p)
	p += 2
	_, p = A.props(d, p)
	while d[p] == START:
		tipo = d[p + 1]
		if tipo != 4:
			p = A.pular(d, p)
			continue
		p += 2
		pr, p = A.props(d, p)
		bx, by, bz = struct.unpack('<HHB', pr[:5])
		while d[p] == START:
			ttipo = d[p + 1]
			p += 2
			pr, p = A.props(d, p)
			x, y = bx + pr[0], by + pr[1]
			while d[p] == START:
				if d[p + 1] == 6:
					ipr, _ = A.props(d, p + 2)
					at = A.attrs_item(ipr, 2)
					for kind in ('aid', 'uid'):
						k = '%s:%d' % (kind, at[kind]) if kind in at else None
						if k and k in procurados:
							achados.setdefault(k, []).append(((x, y, bz), struct.unpack('<H', ipr[:2])[0]))
				p = A.pular(d, p)
			p += 1
		p += 1
	return achados


def acrescentar_dados(linhas_pos, storages, antigos, eventos):
	"""Modo --so: poe no quests_canary_dados.lua so as posicoes, storages e eventos que ainda nao existem."""
	txt = open(DADOS, encoding='latin-1').read()
	ja = set(re.findall(r'\["((?:aid|uid|pos):[^"]+)"\] = \{aid', txt))
	prox = max(int(a) for a in re.findall(r'\{aid = (\d+)', txt)) + 1
	novas = []
	for linha in linhas_pos:
		chave = re.search(r'\["([^"]+)"\]', linha).group(1)
		if chave in ja:
			continue
		novas.append(re.sub(r'aid = \d+', 'aid = %d' % prox, linha))
		prox += 1
	i = txt.index('QC_POS = {')
	j = txt.index('\n}\n', i)
	txt = txt[:j] + ''.join('\n' + l for l in novas) + txt[j:]
	ev_ja = set(re.findall(r'\t\["([^"]+)"\] = \{"', txt.split('QC_EVENTOS = {')[1].split('\n}\n')[0]))
	ev_novos = ['\t["%s"] = {%s},' % (k, ', '.join('"%s"' % e for e in v)) for k, v in sorted(eventos.items()) if k not in ev_ja]
	i = txt.index('QC_EVENTOS = {')
	j = txt.index('\n}\n', i)
	txt = txt[:j] + ''.join('\n' + l for l in ev_novos) + txt[j:]
	st_novos = ['\t["%s"] = %d,' % (k, v) for k, v in sorted(storages.items(), key=lambda kv: kv[1]) if k not in antigos]
	i = txt.index('QS = {')
	j = txt.index('\n}\n', i)
	txt = txt[:j] + ''.join('\n' + l for l in st_novos) + txt[j:]
	open(DADOS, 'w', encoding='latin-1').write(txt)
	print('dados acrescentados: %d posicoes, %d storages, %d eventos de monstro' % (len(novas), len(st_novos), len(ev_novos)))


def main():
	canary = sys.argv[1]
	# --so q1,q2: converte so essas quests e ACRESCENTA ao quests_canary_dados.lua o que for novo (nao reescreve o resto)
	so = None
	if '--so' in sys.argv:
		so = sys.argv[sys.argv.index('--so') + 1].split(',')
	_, _, c2s, _ = ler_otb('data/items/items.otb')
	idx = carregar_posicoes(canary)

	def conv(n):
		n = int(n)
		s = c2s.get(n)
		return s if s else n

	storages = {}

	def storage(nome):
		if nome not in storages:
			storages[nome] = None
		return 'QS["%s"]' % nome

	usados, relatorio = set(), []
	base = canary + '/data-otservbr-global/scripts/quests/'
	os.makedirs(SAIDA, exist_ok=True)
	fontes = []
	for q in (so or QUESTS):
		for raiz, _, arqs in sorted(os.walk(base + q)):
			for f in sorted(arqs):
				if f.endswith('.lua') and f not in PULAR:
					rel = os.path.relpath(os.path.join(raiz, f), base + q)
					fontes.append((q, rel, os.path.join(raiz, f)))
	# no --so, a lib da quest vem junto quando existe (lib/quests/<quest>.lua)
	fontes += [('lib', f, canary + '/data-otservbr-global/lib/quests/' + f) for f in LIBS if not so or f[:-4] in so]
	for quest, nome, caminho in fontes:
		s = open(caminho, encoding='utf-8').read()
		# ids de item nos contextos conhecidos (inclusive listas { a, b } logo depois)
		for ctx in CONTEXTOS:
			s = re.sub('(' + ctx + r')(\{\s*)?((?:\d+\s*,\s*)*\d+)', lambda m: m.group(1) + (m.group(2) or '') + re.sub(r'\d+', lambda n: str(conv(n.group(0))), m.group(3)), s)
		s = re.sub(r'(itemid\s*==\s*\d+\s+and\s+)(\d+)(\s+or\s+)(\d+)', lambda m: m.group(1) + str(conv(m.group(2))) + m.group(3) + str(conv(m.group(4))), s)
		s = re.sub(r'(table\.contains\(\s*\{\s*)((?:\d+\s*,\s*)*\d+)', lambda m: m.group(1) + re.sub(r'\d+', lambda n: str(conv(n.group(0))), m.group(2)), s)
		s = re.sub(r'(revertItem\([^,]+,\s*)(\d+)', lambda m: m.group(1) + str(conv(m.group(2))), s)
		s = re.sub(r'(\[\d+\]\s*=\s*)(\d{4,5})(,)', lambda m: m.group(1) + str(conv(m.group(2))) + m.group(3) if quest == 'the_inquisition_quest' and 'reward' in nome else m.group(0), s)
		# storages
		# local X = Storage.Algo e depois X.Sub / X.Sub[1]: cada Storage.Algo.Sub usado vira storage e o local vira QSTabela
		tabelas = []
		for apelido, base in re.findall(r'local\s+(\w+)\s*=\s*((?:Storage|GlobalStorage)\.[A-Za-z0-9_.]+)\s*$', s, re.M):
			usos = re.findall(r'\b%s((?:\.[A-Za-z_]\w*|\[\d+\])+)' % apelido, s)
			if not usos:
				continue
			for u in usos:
				storage(base + re.sub(r'\[(\d+)\]', r'.\1', u))
			tabelas.append((apelido, base))
		s = re.sub(r'\b(?:Storage|GlobalStorage)\.[A-Za-z0-9_.]+', lambda m: storage(m.group(0)), s)
		for apelido, base in tabelas:
			s = re.sub(r'(local\s+%s\s*=\s*)QS\["%s"\]\s*$' % (apelido, re.escape(base)), lambda m: m.group(1) + 'QSTabela("%s")' % base, s, flags=re.M)
		s = re.sub(r'Game\.(get|set)StorageValue\(\s*"([^"]+)"', lambda m: 'Game.%sStorageValue(%s' % (m.group(1), storage('Game.' + m.group(2))), s)
		s = s.replace('FirstParadoxAcess', storage('FirstParadoxAcess'))
		# eventos: uid/aid/position -> action id nosso
		tipos = dict(re.findall(r'local\s+(\w+)\s*=\s*(Action|MoveEvent)\(\)', s))
		tipos.update(dict(re.findall(r'^(\w+)\s*=\s*(Action|MoveEvent)\(\)', s, re.M)))

		def ev(m):
			obj, metodo = m.group(1), m.group(2)
			t = tipos.get(obj)
			if not t:
				return m.group(0)
			if metodo == 'position' and t == 'MoveEvent':
				return m.group(0)
			return 'QC.%s_%s(%s, ' % (metodo[:3] if metodo != 'position' else 'pos', 'A' if t == 'Action' else 'M', obj)
		s = re.sub(r'(\w+):(uid|aid|position)\(', ev, s)
		s = re.sub(r'QC\.(uid|aid)_(A|M)\((\w+), \)', r'QC.\1_\2(\3)', s)
		s = s.replace('item.uid', 'QC.uid_of(item)').replace('item.actionid', 'QC.aid_of(item)')
		s = s.replace('Game.getStorageValue(', 'QC.gsv(')
		for velho, novo in AJUSTES.get(quest + '/' + nome, []):
			if velho not in s:
				print('AJUSTE NAO APLICADO em %s: %s' % (nome, velho))
			s = s.replace(velho, novo)
		s = dano_positivo(s)
		s = s.replace('logger.error(', 'print(').replace('logger.info(', 'print(').replace('logger.debug(', 'print(')
		for kind, ids in (('uid', re.findall(r'QC\.uid_[AM]\(\w+,\s*([^)]*)\)', s)), ('aid', re.findall(r'QC\.aid_[AM]\(\w+,\s*([^)]*)\)', s))):
			for grupo in ids:
				for n in re.findall(r'\d+', grupo):
					usados.add('%s:%s' % (kind, n))
		# faixas usadas em for (for value = 2050, 2065 do ... QC.uid_A(x, value))
		for a, b in re.findall(r'for\s+\w+\s*=\s*(\d+)\s*,\s*(\d+)\s+do', s):
			for n in range(int(a), int(b) + 1):
				usados.add('uid:%d' % n)
				usados.add('aid:%d' % n)
		for tab_ids in ([] if so else re.findall(r'\[(\d+)\]\s*=', s)):  # (no --so nao: chave de tabela nem sempre e id)
			usados.add('uid:' + tab_ids)
			usados.add('aid:' + tab_ids)
		destino = os.path.join(SAIDA, quest, nome.replace(' ', '_').replace('/', '__')) if quest != 'lib' else 'data/scripts/lib/quests_canary_' + nome
		os.makedirs(os.path.dirname(destino), exist_ok=True)
		cab = '-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py\n'
		open(destino, 'w', encoding='latin-1', errors='replace').write(cab + s)
		for n in re.findall(r'(?<![\w.])(\d{4,5})(?![\w.])', s):
			if 1000 <= int(n) < 30000 and int(n) in c2s and c2s[int(n)] != int(n):
				relatorio.append('%s/%s: %s' % (quest, nome, n))

	# ids que o Canary grava direto no mapa (nao nas tabelas): procura no otservbr.otbm
	faltando = {k for k in usados if k not in idx}
	mapa = os.environ.get('CANARY_MAPA') or canary + '/data-otservbr-global/world/otservbr.otbm'
	if faltando and os.path.exists(mapa):
		achados = ids_no_mapa(mapa, faltando)
		idx.update(achados)
		print('ids achados no mapa do Canary: %d de %d' % (len(achados), len(faltando)))
	elif faltando:
		print('%d ids sem posicao (defina CANARY_MAPA com o otservbr.otbm do Canary para procurar no mapa)' % len(faltando))

	linhas_pos = []
	aids = {}
	for chave in sorted(usados, key=lambda k: (k.split(':')[0], int(k.split(':')[1]))):
		if chave not in idx:
			continue
		aids[chave] = AID_BASE + len(aids)
		ps = ', '.join('{Position(%d, %d, %d), %d}' % (p[0], p[1], p[2], conv(i) if i else 0) for p, i in idx[chave])
		linhas_pos.append('\t["%s"] = {aid = %d, pos = {%s}},' % (chave, aids[chave], ps))
	# storages ja usados mantem o numero (quem ja comecou a quest nao perde o progresso); novos vem depois
	antigos = {}
	if os.path.exists(DADOS):
		antigos = dict((k, int(v)) for k, v in re.findall(r'\["([^"]+)"\] = (\d+),', open(DADOS, encoding='latin-1').read().split('QS = {')[-1]))
	# faixas livres: 49400-49599 (o quest log comeca em 49600) e depois 52000-59999
	usados = set(antigos.values())
	faixas = list(range(STORAGE_BASE, 49600)) + list(range(52000, 60000))
	livres = (n for n in faixas if n not in usados)
	for nome in sorted(storages):
		if nome in antigos:
			storages[nome] = antigos[nome]
		else:
			storages[nome] = next(livres)
	# eventos de criatura dos scripts portados que, no Canary, vem no arquivo do monstro (monster.events)
	nomes_ev = set()
	for raiz, _, arqs in os.walk(SAIDA):
		if so and os.path.basename(raiz) not in so:
			continue
		for f in arqs:
			if f.endswith('.lua'):
				nomes_ev |= set(re.findall(r'CreatureEvent\(\s*"([^"]+)"', open(os.path.join(raiz, f), encoding='latin-1').read()))
	eventos = {}
	for raiz, _, arqs in os.walk(canary + '/data-otservbr-global/monster'):
		for f in arqs:
			t = open(os.path.join(raiz, f), encoding='utf-8', errors='replace').read()
			m = re.search(r'createMonsterType\(\s*"([^"]+)"', t)
			ev = re.search(r'monster\.events\s*=\s*\{([^}]*)\}', t)
			if m and ev:
				lista = [e for e in re.findall(r'"([^"]+)"', ev.group(1)) if e in nomes_ev]
				if lista:
					eventos[m.group(1).lower()] = lista
	if so:
		acrescentar_dados(linhas_pos, storages, antigos, eventos)
		return
	with open(DADOS, 'w', encoding='latin-1') as f:
		f.write('-- FolgaOt: dados das quests portadas do Canary (gerado por tools/portar_quests_canary.py)\n')
		f.write('QC_POS = {\n' + '\n'.join(linhas_pos) + '\n}\n\n')
		f.write('QC_EVENTOS = {\n' + '\n'.join('\t["%s"] = {%s},' % (k, ', '.join('"%s"' % e for e in v)) for k, v in sorted(eventos.items())) + '\n}\n\n')
		f.write('QS = {\n' + '\n'.join('\t["%s"] = %d,' % (k, v) for k, v in sorted(storages.items(), key=lambda kv: kv[1])) + '\n}\n')
	print('arquivos: %d; posicoes: %d (de %d ids usados); storages: %d' % (len(fontes), len(linhas_pos), len(usados), len(storages)))
	if relatorio:
		print('numeros que podem ser id de item (confira):')
		print('\n'.join(sorted(set(relatorio))))


if __name__ == '__main__':
	main()
