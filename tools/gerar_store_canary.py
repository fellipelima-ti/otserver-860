#!/usr/bin/env python3
"""
FolgaOt - ofertas da Store do Canary (opentibiabr) para a nossa Store (data/scripts/helblazer/store_janela.lua).

Uso (na pasta do servidor):
  python3 tools/gerar_store_canary.py <pasta do canary> <Tibia.dat> <Tibia.spr>

Le data/modules/scripts/gamestore/catalog/*.lua do Canary e grava data/lib/core/helblazer_store_canary.lua com:
runas, pocoes, armas de exercicio, decoracoes, moveis, upgrades de casa e outfits completos, so com o que o nosso
cliente desenha (itens com id do cliente <= ao maior do Tibia.dat e no items.otb; outfits com desenho no Tibia.spr).
Os precos do Canary (Tibia Coins) viram FOC divididos por 3 (como as pocoes que ja vendiamos).
Tambem acrescenta os outfits da Store no data/XML/outfits.xml (entre marcadores, unlocked="no").
"""
import json
import math
import os
import re
import struct
import subprocess
import sys
import tempfile

sys.path.insert(0, __file__.rsplit('/', 1)[0])
from estender_itens import ler_otb  # noqa: E402
from desenhar_itens import Sprites, roupa  # noqa: E402

SAIDA = 'data/lib/core/helblazer_store_canary.lua'
OUTFITS = 'data/XML/outfits.xml'

DUMP = r'''
local function proxy(path)
	return setmetatable({}, {__index = function(t, k) return proxy(path .. "." .. k) end, __tostring = function() return path end})
end
GameStore = proxy("GameStore")
setmetatable(_G, {__index = function(t, k) return proxy(k) end})
local function js(s)
	s = s:gsub('\\', '\\\\'):gsub('"', '\\"'):gsub('\n', '\\n'):gsub('[%c]', ' ')
	return '"' .. s .. '"'
end
local function ser(v)
	local t = type(v)
	if t == "number" or t == "boolean" then return tostring(v)
	elseif t == "string" then return js(v)
	elseif t == "table" then
		local mt = getmetatable(v)
		if mt and mt.__tostring then return js(tostring(v)) end
		local parts = {}
		if #v > 0 then for i = 1, #v do parts[#parts + 1] = ser(v[i]) end return "[" .. table.concat(parts, ",") .. "]" end
		for k, x in pairs(v) do parts[#parts + 1] = js(tostring(k)) .. ":" .. ser(x) end
		return "{" .. table.concat(parts, ",") .. "}"
	end
	return "null"
end
local out = {}
for i = 2, #arg do
	local ok, r = pcall(dofile, arg[1] .. "/" .. arg[i] .. ".lua")
	if ok and type(r) == "table" then out[#out + 1] = js(arg[i]) .. ":" .. ser(r) end
end
io.write("{" .. table.concat(out, ",") .. "}")
'''

ARQUIVOS = ['consumables_runes', 'consumables_potions', 'consumables_exercise_weapons', 'house_decorations',
	'house_furniture', 'house_upgrades', 'cosmetics_outfits', 'consumables_casks', 'consumables_kegs', 'beds']


def foc(preco):
	return max(1, int(math.ceil(preco / 3)))


def lua_str(s):
	return '"' + s.replace('\\', '\\\\').replace('"', '\\"') + '"'


def main():
	canary, dat, spr = sys.argv[1:4]
	pasta = canary + '/data/modules/scripts/gamestore/catalog'
	with tempfile.TemporaryDirectory() as tmp:
		lua = os.path.join(tmp, 'd.lua')
		open(lua, 'w').write(DUMP)
		saida = subprocess.run(['lua5.1', lua, pasta] + ARQUIVOS, check=True, capture_output=True, text=True).stdout
	d = json.loads(saida)
	_, _, c2s, _ = ler_otb('data/items/items.otb')
	with open(dat, 'rb') as f:
		_, max_item, max_outfit = struct.unpack('<IHH', f.read(8))
	sprites = Sprites(dat, spr)

	def item(cid):
		if isinstance(cid, int) and cid <= max_item:
			return c2s.get(cid)
		return None

	def visivel(look):
		return look <= max_outfit and look in sprites.roupas and roupa(sprites, look).getbbox() is not None

	blocos = {}
	for chave, arquivo in (('runas', 'consumables_runes'), ('pocoes', 'consumables_potions'), ('exercicio', 'consumables_exercise_weapons'),
			('decoracoes', 'house_decorations'), ('moveis', 'house_furniture'), ('upgrades', 'house_upgrades'),
			('casks', 'consumables_casks'), ('kegs', 'consumables_kegs')):
		linhas = []
		for o in d[arquivo].get('offers', []):
			sid = item(o.get('itemtype'))
			if not sid:
				continue
			qtd = o.get('count') or (500 if chave == 'kegs' else 1)
			linhas.append('\t\t{%s, %d, %d, %d},' % (lua_str(o['name']), sid, qtd, foc(o['price'])))
		blocos[chave] = linhas
	camas = []
	xml = open('data/items/items.xml', encoding='latin-1').read()
	for o in d.get('beds', {}).get('offers', []):
		ids = o.get('itemtype')
		if isinstance(ids, list) and len(ids) == 2 and all(item(i) for i in ids):
			m = re.search(r'<item id="%d".*?partnerdirection" value="(\w+)"' % item(ids[0]), xml, re.S | re.I)
			direcao = m.group(1).lower() if m else 'south'
			camas.append('\t\t{%s, %d, %d, %d, "%s"},' % (lua_str(o['name']), item(ids[0]), item(ids[1]), foc(o['price']), direcao))
	blocos['camas'] = camas
	outfits = []
	for o in d['cosmetics_outfits'].get('offers', []):
		sx = o.get('sexId')
		if not isinstance(sx, dict) or not all(visivel(v) for v in sx.values()):
			continue
		nome = o['name'].replace('Full ', '').replace(' Outfit', '')
		outfits.append((nome, sx['male'], sx['female'], foc(o['price'])))
	blocos['outfits'] = ['\t\t{%s, %d, %d, %d},' % (lua_str(n), m, f, p) for n, m, f, p in outfits]

	with open(SAIDA, 'w', encoding='latin-1') as f:
		f.write('-- FolgaOt: ofertas da Store trazidas do Canary (gerado por tools/gerar_store_canary.py)\n')
		f.write('-- {nome, id do servidor, quantidade, preco em FOC}; outfits: {nome, looktype masculino, feminino, preco}\n')
		f.write('HELBLAZER_STORE_CANARY = {\n')
		for chave in ('runas', 'pocoes', 'exercicio', 'decoracoes', 'moveis', 'upgrades', 'casks', 'kegs', 'camas', 'outfits'):
			f.write('\t%s = {\n%s\n\t},\n' % (chave, '\n'.join(blocos[chave])))
		f.write('}\n')

	# outfits da Store no outfits.xml (so os que ainda nao existem)
	x = open(OUTFITS, encoding='utf-8').read()
	x = re.sub(r'\n?\t<!-- STORE CANARY INICIO -->.*?<!-- STORE CANARY FIM -->', '', x, flags=re.S)
	tem = set(int(v) for v in re.findall(r'looktype="(\d+)"', x))
	novos = []
	for nome, m, fe, _ in outfits:
		for tipo, look in ((0, fe), (1, m)):
			if look not in tem:
				novos.append('\t<outfit type="%d" looktype="%d" name=%s premium="no" unlocked="no" enabled="yes" />' % (tipo, look, lua_str(nome)))
	i = x.rfind('</outfits>')
	x = x[:i].rstrip() + '\n\t<!-- STORE CANARY INICIO -->\n' + '\n'.join(novos) + '\n\t<!-- STORE CANARY FIM -->\n' + x[i:]
	open(OUTFITS, 'w', encoding='utf-8').write(x)
	print(' '.join('%s=%d' % (k, len(v)) for k, v in blocos.items()), '| outfits novos no outfits.xml:', len(novos))


if __name__ == '__main__':
	main()
