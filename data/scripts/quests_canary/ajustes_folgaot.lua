--[[
	FolgaOt - ajustes nas quests portadas do Canary, onde o nosso mapa (global 8.60) e diferente

	Pits of Inferno: no mapa 8.60 a area da entrada (andares 9 a 12) nao se liga sozinha a area dos tronos,
	dos bosses e da sala do tesouro (andar 15 e a sala do andar 11): no Canary isso e feito pelas 15
	alavancas, que no nosso mapa estao em outros lugares. Aqui um portal no andar 12 leva ao andar 15
	(level 80+). As 15 alavancas do Canary que existem no nosso mapa continuam funcionando.
]]

local POI_PORTAL = Position(32801, 32330, 12)
local POI_DESTINO = Position(32801, 32332, 15)
local POI_AID = 48997
local POI_LEVEL = 80

local iniciar = GlobalEvent("FolgaOtAjustesQuestsCanary")
function iniciar.onStartup()
	local tile = Tile(POI_PORTAL)
	if tile then
		local portal = tile:getItemById(1387) or Game.createItem(1387, 1, POI_PORTAL)
		if portal then
			portal:setActionId(POI_AID)
			portal:setAttribute(ITEM_ATTRIBUTE_DESCRIPTION, "Leva as profundezas da Pits of Inferno (level " .. POI_LEVEL .. "+).")
		end
	end
	return true
end
iniciar:register()

local portal = MoveEvent()
portal:type("stepin")
function portal.onStepIn(creature, item, position, fromPosition)
	local player = creature:getPlayer()
	if not player then
		return true
	end
	if player:getLevel() < POI_LEVEL and not player:getGroup():getAccess() then
		player:teleportTo(fromPosition, true)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("[Pits of Inferno] Precisa de level %d para descer.", POI_LEVEL))
		return true
	end
	player:teleportTo(POI_DESTINO)
	POI_DESTINO:sendMagicEffect(CONST_ME_FIREAREA)
	player:say("As profundezas da Pits of Inferno...", TALKTYPE_MONSTER_SAY)
	return true
end
portal:aid(POI_AID)
portal:register()

-- Paradox Tower: os pisos do ultimo andar (QS ...Reward.*) "queimam" os baus; os baus usam esses mesmos storages
local PARADOX = {[32477] = "Egg", [32478] = "Gold", [32479] = "Talon", [32480] = "Wand"}
for _, b in ipairs(HELBLAZER_BAUS or {}) do
	if b.pos.z == 1 and b.pos.y == 31900 and PARADOX[b.pos.x] and b.quest == "The Paradox Tower" then
		b.storage = QS["Storage.Quest.U7_24.TheParadoxTower.Reward." .. PARADOX[b.pos.x]]
	end
end
