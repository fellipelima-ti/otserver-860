#!/usr/bin/env python3
"""
FolgaOt - portais simples do Canary (startup/tables/teleport.lua, TeleportUnique) que no mapa nao tem destino.

Uso (na pasta do servidor):  python3 tools/gerar_portais_canary.py <pasta do canary>
Grava data/scripts/helblazer/portais_canary.lua: ao ligar, o portal de cada posicao (se existir no nosso mapa e
estiver sem destino) recebe o destino da tabela do Canary.
"""
import re
import sys

sys.path.insert(0, __file__.rsplit('/', 1)[0])
from estender_itens import ler_otb  # noqa: E402

SAIDA = 'data/scripts/helblazer/portais_canary.lua'


def main():
	canary = sys.argv[1]
	_, _, c2s, _ = ler_otb('data/items/items.otb')
	t = open(canary + '/data-otservbr-global/startup/tables/teleport.lua').read()
	t = t[t.index('TeleportUnique = {'):]
	linhas = []
	for m in re.finditer(r'\[(\d+)\]\s*=\s*\{(.*?)\n\t\},', t, re.S):
		corpo = m.group(2)
		item = re.search(r'itemId\s*=\s*(\d+)', corpo)
		pos = re.search(r'itemPos\s*=\s*\{\s*x\s*=\s*(\d+),\s*y\s*=\s*(\d+),\s*z\s*=\s*(\d+)', corpo)
		dest = re.search(r'destination\s*=\s*\{\s*x\s*=\s*(\d+),\s*y\s*=\s*(\d+),\s*z\s*=\s*(\d+)', corpo)
		if item and pos and dest:
			linhas.append('\t{%d, Position(%s, %s, %s), Position(%s, %s, %s)},' % ((c2s.get(int(item.group(1)), 0),) + pos.groups() + dest.groups()))
	with open(SAIDA, 'w') as f:
		f.write('''-- FolgaOt: portais simples do mapa do Canary sem destino no nosso mapa (gerado por tools/gerar_portais_canary.py)
-- {id do portal, onde fica, para onde leva}
local PORTAIS = {
%s
}

local iniciar = GlobalEvent("FolgaOtPortaisCanary")
function iniciar.onStartup()
	local ok = 0
	for _, p in ipairs(PORTAIS) do
		local tile = Tile(p[2])
		local item = tile and (tile:getItemById(p[1]) or tile:getItemByType(ITEM_TYPE_TELEPORT))
		local tp = item and Teleport(item:getUniqueId())
		if tp and Tile(p[3]) then
			local d = tp:getDestination()
			if not d or d.x == 0 then
				tp:setDestination(p[3])
				ok = ok + 1
			end
		end
	end
	print(">> [Portais do Canary] " .. ok .. " portais ganharam destino")
	return true
end
iniciar:register()
''' % '\n'.join(linhas))
	print('portais: %d' % len(linhas))


if __name__ == '__main__':
	main()
