--[[
	FolgaOt - Barco VIP no porto de Thais (andar 6, em volta de 32310, 32218)

	- Os portais antigos do barco saem ao ligar o servidor.
	- O Guia VIP Valentim fica no meio do barco e leva quem tem VIP para as cidades VIP.
	- Entrada so para VIP: quem nao e VIP e tenta entrar no barco volta para onde estava (a equipe passa).
]]

local BARCO = {de = Position(32304, 32214, 6), ate = Position(32316, 32225, 6)}

local function noBarco(pos)
	return pos.z == BARCO.de.z and pos.x >= BARCO.de.x and pos.x <= BARCO.ate.x and pos.y >= BARCO.de.y and pos.y <= BARCO.ate.y
end

-- tira os portais do barco
local limpar = GlobalEvent("FolgaOtBarcoVipLimpar")
function limpar.onStartup()
	local n = 0
	for x = BARCO.de.x, BARCO.ate.x do
		for y = BARCO.de.y, BARCO.ate.y do
			local tile = Tile(Position(x, y, BARCO.de.z))
			local item = tile and tile:getItemByType(ITEM_TYPE_TELEPORT)
			while item do
				item:remove()
				n = n + 1
				item = tile:getItemByType(ITEM_TYPE_TELEPORT)
			end
		end
	end
	print(string.format(">> [VIP] Barco VIP de Thais: %d portal(is) tirado(s)", n))
	return true
end
limpar:register()

-- entrada so para VIP
local entrada = MoveEvent()
entrada:type("stepin")
function entrada.onStepIn(creature, item, position, fromPosition)
	local player = creature:getPlayer()
	if not player or noBarco(fromPosition) or helblazerEhVip(player) or player:getGroup():getAccess() then
		return true
	end
	if fromPosition.x == 0 or fromPosition == position then
		player:teleportTo(player:getTown():getTemplePosition())
	else
		player:teleportTo(fromPosition, true)
	end
	position:sendMagicEffect(CONST_ME_POFF)
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "[VIP] O barco VIP leva as cidades VIP (" .. helblazerCidadesVipTexto() ..
		") e so entra quem tem VIP. Compre com FolgaCoins: !vip")
	return true
end
for x = BARCO.de.x, BARCO.ate.x do
	for y = BARCO.de.y, BARCO.ate.y do
		entrada:position(Position(x, y, BARCO.de.z))
	end
end
entrada:register()
