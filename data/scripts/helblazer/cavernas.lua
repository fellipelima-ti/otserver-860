--[[
	FolgaOt - portais das 12 hunts da Folgaria (casa do Jai da Boavista)

	Cada portal tem o action id 47901 a 47912 (criados por tools/criar_folgaria.py).
	Para abrir uma hunt, edite data/lib/core/helblazer_cavernas.lua.
	Enquanto o destino for nil, o portal avisa "em breve" e devolve o jogador.
]]

-- a lista das hunts fica em data/lib/core/helblazer_cavernas.lua (o Jai da Boavista tambem le)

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
		voltar(string.format("[Folgaria] %s: em breve! Novos monstros estao chegando.", c and c.nome or ("Hunt " .. n)))
		return true
	end
	if player:getLevel() < c.level then
		voltar(string.format("[Folgaria] %s: precisa de level %d.", c.nome, c.level))
		return true
	end
	player:teleportTo(c.destino)
	c.destino:sendMagicEffect(CONST_ME_TELEPORT)
	player:sendTextMessage(MESSAGE_INFO_DESCR, "[Folgaria] Bem-vindo a " .. c.nome .. ".")
	return true
end
for i = 1, 12 do
	portal:aid(AID + i)
end
portal:register()
