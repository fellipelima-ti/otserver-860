-- FolgaOt: lua cheia da Grimvale (Feroxa), porte do data-otservbr-global/lib/quests/grimvale.lua do Canary.
-- Chamado por quests_canary/grimvale/globalevents_grimvale_feroxa.lua no dia 13.
-- Os mapas da arena (world_changes/full_moon/middle.otbm e final.otbm) estao em mapas_extra_lua_cheia.lua e o
-- Game.loadMap (extra_canary.lua) troca o conteudo dos pisos. Diferente do Canary, no fim a arena volta ao normal e o
-- evento fica livre de novo (o servidor pode ficar dias ligado).
local ARENA_CENTRO = Position(33430, 31537, 11)
local SAIDA = Position(33419, 31539, 10)
local FEROXA = Position(33380, 31537, 11)
local TELEPORTE = Position(33430, 31537, 11)
local FIM_DO_EVENTO = 60 * 60 * 1000 -- 1 h depois da Feroxa aparecer a arena volta ao normal

local function mapa(nome)
	Game.loadMap(DATA_DIRECTORY .. "/world/world_changes/full_moon/" .. nome .. ".otbm")
end

local function terminar()
	if MapasLuaCheia and MapasLuaCheia.original then
		for _, c in ipairs(Game.getSpectators(ARENA_CENTRO, false, true, 18, 18, 18, 18)) do
			c:teleportTo(SAIDA)
		end
		CanaryAplicarPisos(MapasLuaCheia.original)
	end
	local f = Creature("Feroxa")
	if f then f:remove() end
	Game.setStorageValue(QS["GlobalStorage.Feroxa.Active"], 0)
	Game.broadcastMessage("The full moon has set over Grimvale.", MESSAGE_EVENT_ADVANCE)
end

local function feroxaDeNovo(id)
	if not Creature(id) then
		return
	end
	-- como no Canary: enquanto a Feroxa estiver viva, a cada 5 minutos aparece outra
	local feroxa = Game.createMonster("Feroxa", FEROXA, true, true)
	if feroxa then
		addEvent(feroxaDeNovo, 5 * 60 * 1000, feroxa:getId())
	end
end

local function final()
	for _, c in ipairs(Game.getSpectators(ARENA_CENTRO, false, false, 18, 18, 18, 18)) do
		if c:isPlayer() then
			c:teleportTo(SAIDA)
		end
	end
	local tp = Tile(TELEPORTE) and Tile(TELEPORTE):getItemById(1387)
	if tp then
		tp:remove()
		tp = Game.createItem(42761, 1, TELEPORTE)
		if tp then
			tp:setDestination(SAIDA)
			tp:setActionId(12450)
		end
	end
	Game.broadcastMessage("You are the contenders. This is your only chance to break the Curse of The Full Moon. Make it count!", MESSAGE_EVENT_ADVANCE)
	local feroxa = Game.createMonster("Feroxa", FEROXA, true, true)
	if feroxa then
		addEvent(feroxaDeNovo, 5 * 60 * 1000, feroxa:getId())
	end
	addEvent(terminar, FIM_DO_EVENTO)
end

-- no Canary apaga a area antes de carregar o mapa da lua cheia; aqui cada piso e refeito inteiro pelo Game.loadMap
function removeItems() end

function grimvaleSpectators()
	if QC.gsv(QS["GlobalStorage.Feroxa.Active"]) == 2 then
		addEvent(mapa, 15 * 60 * 1000, "final")
		addEvent(Game.broadcastMessage, 15 * 60 * 1000, "The full moon is completely exposed: Feroxa awaits!", MESSAGE_EVENT_ADVANCE)
		addEvent(final, 30 * 60 * 1000)
		Game.setStorageValue(QS["GlobalStorage.Feroxa.Active"], 3)
		return true
	end
	Game.setStorageValue(QS["GlobalStorage.Feroxa.Active"], 2)
	addEvent(grimvaleSpectators, 15 * 60 * 1000)
	addEvent(Game.broadcastMessage, 15 * 60 * 1000, "Half of the current full moon is visible now, there are still a lot of clouds in front of it.", MESSAGE_EVENT_ADVANCE)
end
