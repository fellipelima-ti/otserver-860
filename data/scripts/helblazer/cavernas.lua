--[[
	FolgaOt - portais das hunts VIP (espalhados em volta de Rhyves)

	Cada portal tem o action id 47901 a 47906 (criados por tools/criar_folgaria.py).
	Para abrir uma hunt, edite data/lib/core/helblazer_cavernas.lua.
	Enquanto o destino for nil, o portal avisa "em breve" e devolve o jogador.
]]

-- a lista das hunts fica em data/lib/core/helblazer_cavernas.lua

local AID = 47900

local portal = MoveEvent()
portal:type("stepin")
function portal.onStepIn(creature, item, position, fromPosition)
	local player = creature:getPlayer()
	if not player then
		return true
	end
	local n = item:getActionId() - AID
	local c = FOLGARIA_CAVERNAS[n]
	local function voltar(texto)
		player:teleportTo(fromPosition, true)
		fromPosition:sendMagicEffect(CONST_ME_POFF)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, texto)
	end
	if not c or not c.destino then
		voltar(string.format("[Hunt] %s: em breve! Novos monstros estao chegando.", c and c.nome or ("Hunt " .. n)))
		return true
	end
	if helblazerEhVip and not helblazerEhVip(player) and not player:getGroup():getAccess() then
		voltar(string.format("[VIP] %s e uma hunt VIP. Compre VIP com FolgaCoins: !vip", c.nome))
		return true
	end
	if player:getLevel() < c.level and not player:getGroup():getAccess() then
		voltar(string.format("[Hunt] %s: precisa de level %d.", c.nome, c.level))
		return true
	end
	player:teleportTo(c.destino)
	c.destino:sendMagicEffect(CONST_ME_TELEPORT)
	player:sendTextMessage(MESSAGE_INFO_DESCR, "[Hunt] Bem-vindo a " .. c.nome .. ".")
	return true
end
for i = 1, #FOLGARIA_CAVERNAS do
	portal:aid(AID + i)
end
portal:register()

-- ao ligar: a descricao de cada portal diz a hunt e o level (no look)
local descricao = GlobalEvent("FolgaOtPortaisHunts")
function descricao.onStartup()
	for i, pos in pairs(FOLGARIA_PORTAIS_POS) do
		local tile = Tile(pos)
		local item = tile and tile:getItemById(1387)
		local c = FOLGARIA_CAVERNAS[i]
		if item and c then
			item:setAttribute(ITEM_ATTRIBUTE_DESCRIPTION, string.format("Portal VIP para %s (level %d+).", c.nome, c.level))
		end
	end
	return true
end
descricao:register()
