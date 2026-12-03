--[[
	FolgaOt - Centro de Treino VIP (treino de skill online)

	Portal de entrada em Thais (32353, 32219, 7), so para VIP (a equipe passa).
	Dentro: varios andares de cabines com um Saco de Pancada em cada uma (gerado por tools/criar_treino.py;
	posicoes em data/lib/core/helblazer_treino.lua). Todo o predio e zona sem PvP.
	Quem esta la dentro nao e expulso por ficar parado (pode treinar AFK).
	Se o VIP acabar, o jogador e levado de volta para Thais.
]]

local PORTAL_POS = Position(32353, 32219, 7)
local VOLTA = Position(32353, 32220, 7)
local AID = 47995
local PORTAL = 1387

local function dentro(pos)
	local t = HELBLAZER_TREINO
	if not t then
		return false
	end
	if pos.x < t.de.x or pos.x > t.ate.x or pos.y < t.de.y or pos.y > t.ate.y then
		return false
	end
	for _, z in ipairs(t.andares) do
		if pos.z == z then
			return true
		end
	end
	return false
end

local function ehVip(player)
	return player:getGroup():getAccess() or (helblazerEhVip and helblazerEhVip(player))
end

-- ao ligar: portal de entrada com o action id (usa o portal que ja esta no mapa ou cria um)
local iniciar = GlobalEvent("FolgaOtTreinoOnlinePortal")
function iniciar.onStartup()
	local tile = Tile(PORTAL_POS)
	if not tile then
		print(">> [Centro de Treino] a posicao do portal de entrada nao existe no mapa")
		return true
	end
	local item = tile:getItemById(PORTAL) or Game.createItem(PORTAL, 1, PORTAL_POS)
	if item then
		item:setActionId(AID)
		item:setAttribute(ITEM_ATTRIBUTE_DESCRIPTION, "Centro de Treino VIP: cabines com saco de pancada para treinar skill e magia.")
	end
	return true
end
iniciar:register()

local entrar = MoveEvent()
entrar:type("stepin")
function entrar.onStepIn(creature, item, position, fromPosition)
	local player = creature:getPlayer()
	if not player then
		return true
	end
	if not ehVip(player) then
		player:teleportTo(VOLTA, true)
		VOLTA:sendMagicEffect(CONST_ME_POFF)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "[VIP] O Centro de Treino e so para VIP. Compre VIP com FolgaCoins: !vip")
		return true
	end
	if not HELBLAZER_TREINO then
		player:teleportTo(VOLTA, true)
		player:sendCancelMessage("O Centro de Treino ainda nao foi aberto.")
		return true
	end
	player:teleportTo(HELBLAZER_TREINO.chegada)
	HELBLAZER_TREINO.chegada:sendMagicEffect(CONST_ME_TELEPORT)
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format(
		"[Treino] Bem-vindo ao Centro de Treino VIP! Fique numa cabine e ataque o Saco de Pancada. Sao %d cabines em %d andares (buraco desce, escada sobe). Aqui voce nao e desconectado por ficar parado.",
		HELBLAZER_TREINO.cabines, #HELBLAZER_TREINO.andares))
	return true
end
entrar:aid(AID)
entrar:register()

-- a cada minuto: quem esta treinando nao e expulso por ficar parado; quem perdeu o VIP volta para Thais
local guarda = GlobalEvent("FolgaOtTreinoOnlineGuarda")
function guarda.onThink(interval)
	for _, player in ipairs(Game.getPlayers()) do
		if dentro(player:getPosition()) then
			if ehVip(player) then
				player:resetIdleTime()
			else
				player:teleportTo(VOLTA)
				VOLTA:sendMagicEffect(CONST_ME_TELEPORT)
				player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "[VIP] Seu VIP acabou e voce saiu do Centro de Treino. Renove com !vip comprar.")
			end
		end
	end
	return true
end
guarda:interval(60000)
guarda:register()
