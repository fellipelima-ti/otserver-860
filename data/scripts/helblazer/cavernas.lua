--[[
	FolgaOt - salao das 12 cavernas da Folgaria (cidade VIP)

	Cada portal do salao tem o action id 47901 a 47912 (criados por tools/criar_folgaria.py).
	Para abrir uma caverna, ponha o nome, o level minimo e o destino (Position) na linha dela.
	Enquanto o destino for nil, o portal avisa "em breve" e devolve o jogador.
]]

FOLGARIA_CAVERNAS = {
	[1]  = {nome = "Caverna 1",  level = 0, destino = nil},
	[2]  = {nome = "Caverna 2",  level = 0, destino = nil},
	[3]  = {nome = "Caverna 3",  level = 0, destino = nil},
	[4]  = {nome = "Caverna 4",  level = 0, destino = nil},
	[5]  = {nome = "Caverna 5",  level = 0, destino = nil},
	[6]  = {nome = "Caverna 6",  level = 0, destino = nil},
	[7]  = {nome = "Caverna 7",  level = 0, destino = nil},
	[8]  = {nome = "Caverna 8",  level = 0, destino = nil},
	[9]  = {nome = "Caverna 9",  level = 0, destino = nil},
	[10] = {nome = "Caverna 10", level = 0, destino = nil},
	[11] = {nome = "Caverna 11", level = 0, destino = nil},
	[12] = {nome = "Caverna 12", level = 0, destino = nil},
}

local AID = 47900
-- piso logo abaixo de cada portal (o salao tem os portais nas linhas 42 e 47; o jogador volta 1 para o sul)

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
		voltar(string.format("[Folgaria] %s: em breve! Novos monstros estao chegando.", c and c.nome or ("Caverna " .. n)))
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
