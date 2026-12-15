#!/usr/bin/env python3
"""
FolgaOt - gera o quest log (data/XML/quests.xml) e data/lib/core/helblazer_quest_log.lua.

Uso (na pasta do servidor, depois de tools/gerar_baus_quest.py e tools/portar_quests_canary.py):
  python3 tools/gerar_quest_log.py

- Cada quest de bau (data/lib/core/helblazer_baus.lua) vira uma quest no quest log; ela aparece quando o
  jogador abre o primeiro bau dela (storage 49600+, gravado por data/scripts/helblazer/baus_quest.lua) e cada
  recompensa pega vira uma missao concluida.
- Banshee, Pits of Inferno e Inquisition ganham as etapas das quests portadas do Canary (selos, tronos, salas).
"""
import json
import os
import re
import subprocess
import sys
import tempfile
import xml.etree.ElementTree as ET
from xml.sax.saxutils import quoteattr

BAUS = 'data/lib/core/helblazer_baus.lua'
DADOS = 'data/scripts/lib/quests_canary_dados.lua'
SAIDA_XML = 'data/XML/quests.xml'
SAIDA_LUA = 'data/lib/core/helblazer_quest_log.lua'
LOG_BASE = 49600

PARADOX = {32477: 'Egg', 32478: 'Gold', 32479: 'Talon', 32480: 'Wand'}

EXTRAS = {
	'The Queen Of The Banshees': [
		('O primeiro selo', 'Storage.Quest.U7_2.TheQueenOfTheBanshees.FirstSeal', 1, 1, 'Voce passou pelo selo dos fantasmas.'),
		('O segundo selo', 'Storage.Quest.U7_2.TheQueenOfTheBanshees.SecondSeal', 1, 1, 'Voce passou pelo selo das perolas.'),
		('O terceiro selo', 'Storage.Quest.U7_2.TheQueenOfTheBanshees.ThirdSeal', 1, 1, 'Voce passou pelo selo das alavancas.'),
		('O quarto selo', 'Storage.Quest.U7_2.TheQueenOfTheBanshees.FourthSeal', 1, 1, 'Voce passou pelo selo do sacrificio de sangue.'),
		('O quinto selo', 'Storage.Quest.U7_2.TheQueenOfTheBanshees.FifthSeal', 1, 1, 'Voce passou pelo selo do caminho certo.'),
		('O sexto selo', 'Storage.Quest.U7_2.TheQueenOfTheBanshees.SixthSeal', 1, 1, 'Voce passou pelo selo das fogueiras.'),
	],
	'The Pits Of Inferno': [
		('Trono de Infernatil', 'Storage.Quest.U7_9.ThePitsOfInferno.ThroneInfernatil', 1, 1, 'Voce absorveu o espirito de Infernatil.'),
		('Trono de Tafariel', 'Storage.Quest.U7_9.ThePitsOfInferno.ThroneTafariel', 1, 1, 'Voce absorveu o espirito de Tafariel.'),
		('Trono de Verminor', 'Storage.Quest.U7_9.ThePitsOfInferno.ThroneVerminor', 1, 1, 'Voce absorveu o espirito de Verminor.'),
		('Trono de Apocalypse', 'Storage.Quest.U7_9.ThePitsOfInferno.ThroneApocalypse', 1, 1, 'Voce absorveu o espirito de Apocalypse.'),
		('Trono de Bazir', 'Storage.Quest.U7_9.ThePitsOfInferno.ThroneBazir', 1, 1, 'Voce absorveu o espirito de Bazir.'),
		('Trono de Ashfalor', 'Storage.Quest.U7_9.ThePitsOfInferno.ThroneAshfalor', 1, 1, 'Voce absorveu o espirito de Ashfalor.'),
		('Trono de Pumin', 'Storage.Quest.U7_9.ThePitsOfInferno.ThronePumin', 10, 10, 'Voce absorveu o espirito de Pumin.'),
	],
}

INQUISITION_SALAS = ['Ushuriel', 'Zugurosh', 'Madareth', 'Latrivan e Golgordan', 'Annihilon', 'Hellgorak', 'Shadow Nexus']


def ler_baus():
	s = open(BAUS, encoding='latin-1').read()
	out = []
	for m in re.finditer(r'\{pos = Position\((\d+), (\d+), (\d+)\), bau = \d+, storage = (\d+), quest = "([^"]+)"(.*?)\},\n', s):
		x, y, z, st, quest, resto = int(m.group(1)), int(m.group(2)), int(m.group(3)), int(m.group(4)), m.group(5), m.group(6)
		pm = re.search(r'premio = \{(.*?\})\}', resto)
		premio = [(int(a), int(b)) for a, b in re.findall(r'\{(\d+), (\d+)\}', pm.group(1))] if pm else []
		out.append({'pos': (x, y, z), 'storage': st, 'quest': quest, 'premio': premio, 'horas': 'horas =' in resto,
			'recipiente': 'recipiente =' in resto})
	return out


CATALOGO = '/data-otservbr-global/lib/core/quests/catalog'
DUMP = r'''
local function proxy(path)
	return setmetatable({}, {__index = function(t, k) return proxy(path .. "." .. k) end, __tostring = function() return path end})
end
setmetatable(_G, {__index = function(t, k) return proxy(k) end})
local function js(s)
	s = tostring(s):gsub('\\', '\\\\'):gsub('"', '\\"'):gsub('\n', ' '):gsub('[%c]', ' ')
	return '"' .. s .. '"'
end
local out = {}
for i = 2, #arg do
	local ok, q = pcall(dofile, arg[1] .. "/" .. arg[i])
	if ok and type(q) == "table" and q.name then
		local ms = {}
		for _, m in pairs(q.missions or {}) do
			local d = type(m.description) == "string" and m.description or ""
			local st = {}
			for k, v in pairs(type(m.states) == "table" and m.states or {}) do
				if type(v) == "string" then st[#st + 1] = "[" .. tonumber(k) .. "," .. js(v) .. "]" end
			end
			ms[#ms + 1] = string.format('{"n":%s,"s":%s,"a":%d,"b":%d,"d":%s,"id":%d,"st":[%s]}', js(m.name or ""), js(m.storageId),
				tonumber(m.startValue) or 0, tonumber(m.endValue) or 0, js(d), tonumber(m.missionId) or 0, table.concat(st, ","))
		end
		out[#out + 1] = string.format('{"nome":%s,"s":%s,"v":%d,"m":[%s]}', js(q.name), js(q.startStorageId), tonumber(q.startStorageValue) or 1, table.concat(ms, ","))
	end
end
io.write("[" .. table.concat(out, ",") .. "]")
'''


def quests_do_canary(qs, ja):
	"""Missoes do quest log do Canary cujas storages existem no nosso servidor (quests portadas)."""
	canary = os.environ.get('CANARY', '/home/user/opentibiabr/canary')
	pasta = canary + CATALOGO
	if not os.path.isdir(pasta):
		print('catalogo do Canary nao encontrado (CANARY=%s): quests do Canary ficam fora do log' % canary)
		return []
	with tempfile.TemporaryDirectory() as tmp:
		lua = os.path.join(tmp, 'd.lua')
		open(lua, 'w').write(DUMP)
		# o Canary usa o "\\z" do Lua 5.4 (texto quebrado em varias linhas), que o lua5.1 nao entende
		copia = os.path.join(tmp, 'catalogo')
		os.makedirs(copia)
		for f in os.listdir(pasta):
			if f.endswith('.lua'):
				t = open(os.path.join(pasta, f), encoding='utf-8', errors='replace').read()
				open(os.path.join(copia, f), 'w', encoding='utf-8').write(re.sub(r'\\z\s*', '', t))
		saida = subprocess.run(['lua5.1', lua, copia] + sorted(os.listdir(copia)), capture_output=True, text=True).stdout
	blocos = []
	for q in json.loads(saida or '[]'):
		if q['nome'].lower() in ja:
			continue
		ms = [m for m in sorted(q['m'], key=lambda m: m['id']) if m['s'] in qs]
		if not ms:
			continue
		ini = qs.get(q['s'], qs[ms[0]['s']])
		linhas = ['\t<quest name=%s startstorageid="%d" startstoragevalue="%d">' % (quoteattr(q['nome']), ini, q['v'] if q['s'] in qs else ms[0]['a'])]
		for m in ms:
			attrs = 'name=%s storageid="%d" startvalue="%d" endvalue="%d"' % (quoteattr(m['n'] or q['nome']), qs[m['s']], m['a'], max(m['a'], m['b']))
			if m['st']:
				linhas.append('\t\t<mission %s>' % attrs)
				for k, v in sorted(m['st']):
					linhas.append('\t\t\t<missionstate id="%d" description=%s />' % (k, quoteattr(v)))
				linhas.append('\t\t</mission>')
			else:
				linhas.append('\t\t<mission %s description=%s />' % (attrs, quoteattr(m['d'] or m['n'] or q['nome'])))
		linhas.append('\t</quest>')
		blocos.append('\n'.join(linhas))
	return blocos


def main():
	nomes = {}
	for it in ET.parse('data/items/items.xml').getroot():
		n = it.get('name')
		if it.get('id'):
			nomes[int(it.get('id'))] = n
		elif it.get('fromid'):
			for i in range(int(it.get('fromid')), int(it.get('toid')) + 1):
				nomes[i] = n
	qs = dict((k, int(v)) for k, v in re.findall(r'\["([^"]+)"\] = (\d+),', open(DADOS, encoding='latin-1').read().split('QS = {')[1]))
	# storages dos NPCs convertidos do Canary (tools/converter_npcs_canary.py) tambem contam
	if os.path.exists('tools/npcs_canary_storages.json'):
		for k, v in json.load(open('tools/npcs_canary_storages.json')).items():
			qs.setdefault(k, int(v))
	baus = ler_baus()
	for b in baus:
		if b['quest'] == 'The Paradox Tower' and b['pos'][1] == 31900 and b['pos'][2] == 1 and b['pos'][0] in PARADOX:
			b['storage'] = qs['Storage.Quest.U7_24.TheParadoxTower.Reward.' + PARADOX[b['pos'][0]]]

	quests = {}
	for b in baus:
		if b['quest'] == 'Chave':
			continue
		quests.setdefault(b['quest'], []).append(b)
	ordem = sorted(quests)
	log = {q: LOG_BASE + i for i, q in enumerate(ordem)}

	xml = ['<?xml version="1.0" encoding="UTF-8"?>', '<!-- FolgaOt: gerado por tools/gerar_quest_log.py -->', '<quests>']
	for q in ordem:
		xml.append('\t<quest name=%s startstorageid="%d" startstoragevalue="1">' % (quoteattr(q), log[q]))
		grupos = {}
		for b in quests[q]:
			if not b['horas']:
				grupos.setdefault(b['storage'], []).append(b)
		for st, bs in sorted(grupos.items()):
			itens = []
			for b in bs:
				txt = ', '.join(('%d %s' % (c, nomes.get(i, 'item')) if c > 1 else nomes.get(i, 'item')) for i, c in b['premio'])
				itens.append(txt)
			nome = ('Escolha uma: ' if len(bs) > 1 else 'Recompensa: ') + ' ou '.join(itens)
			nome = nome[:120]
			xml.append('\t\t<mission name=%s storageid="%d" startvalue="1" endvalue="1">' % (quoteattr(nome), st))
			xml.append('\t\t\t<missionstate id="1" description=%s />' % quoteattr('Voce pegou esta recompensa.'))
			xml.append('\t\t</mission>')
		for nome, chave, ini, fim, desc in EXTRAS.get(q, []):
			if chave in qs:
				xml.append('\t\t<mission name=%s storageid="%d" startvalue="%d" endvalue="%d">' % (quoteattr(nome), qs[chave], ini, fim))
				xml.append('\t\t\t<missionstate id="%d" description=%s />' % (fim, quoteattr(desc)))
				xml.append('\t\t</mission>')
		if q == 'The Inquisition Quest' and 'Storage.Quest.U8_2.TheInquisitionQuest.EnterTeleport' in qs:
			xml.append('\t\t<mission name="As salas da Inquisicao" storageid="%d" startvalue="0" endvalue="6">' % qs['Storage.Quest.U8_2.TheInquisitionQuest.EnterTeleport'])
			for i, sala in enumerate(INQUISITION_SALAS):
				prox = INQUISITION_SALAS[i + 1] if i + 1 < len(INQUISITION_SALAS) else None
				desc = 'Voce chegou a sala de %s.' % sala + (' Derrote o guardiao e passe para a sala de %s.' % prox if prox else ' Escolha um dos baus da sala do tesouro.')
				xml.append('\t\t\t<missionstate id="%d" description=%s />' % (i, quoteattr(desc)))
			xml.append('\t\t</mission>')
		xml.append('\t</quest>')
	# quests proprias do FolgaOt (data/XML/quests_folgaot.xml) entram no comeco da lista
	try:
		proprias = open('data/XML/quests_folgaot.xml', encoding='utf-8').read()
		blocos = re.findall(r'\t<quest .*?</quest>', proprias, re.S)
		xml[3:3] = blocos
	except FileNotFoundError:
		pass
	# quests portadas do Canary: as missoes do quest log dele (so as storages que existem aqui)
	canary = quests_do_canary(qs, {q.lower() for q in ordem})
	xml.extend(canary)
	xml.append('</quests>')
	open(SAIDA_XML, 'w', encoding='utf-8').write('\n'.join(xml) + '\n')
	with open(SAIDA_LUA, 'w', encoding='latin-1') as f:
		f.write('-- FolgaOt: storage de cada quest no quest log (gerado por tools/gerar_quest_log.py)\n')
		f.write('HELBLAZER_QUEST_LOG = {\n' + '\n'.join('\t[%s] = %d,' % (quoteattr(q).replace("'", '"'), v) for q, v in sorted(log.items(), key=lambda kv: kv[1])) + '\n}\n')
	print('quests no quest log: %d (+%d do quest log do Canary)' % (len(ordem), len(canary)))


if __name__ == '__main__':
	main()
