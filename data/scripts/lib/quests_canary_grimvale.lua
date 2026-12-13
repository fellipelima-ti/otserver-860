-- FolgaOt: funcoes da lua cheia da Grimvale (Feroxa) usadas por quests_canary/grimvale/globalevents_grimvale_feroxa.lua.
-- No Canary o evento apaga a area da Feroxa e carrega os mapas world_changes/full_moon, que nao vieram para o FolgaOt:
-- aqui o mapa nao e mexido; ficam os avisos e a Feroxa aparece no fim, como no Canary.
local FEROXA = Position(33380, 31537, 11)

function removeItems() end -- (no Canary apaga a area para carregar o mapa da lua cheia)

local function chamarFeroxa()
	if not Creature("Feroxa") then
		Game.createMonster("Feroxa", FEROXA, true, true)
	end
	Game.broadcastMessage("The full moon is completely exposed: Feroxa awaits!", MESSAGE_EVENT_ADVANCE)
	-- libera o evento de novo no proximo dia de lua cheia
	addEvent(Game.setStorageValue, 24 * 60 * 60 * 1000, QS["GlobalStorage.Feroxa.Active"], 0)
end

function grimvaleSpectators()
	Game.setStorageValue(QS["GlobalStorage.Feroxa.Active"], 2)
	addEvent(Game.broadcastMessage, 15 * 60 * 1000, "Half of the current full moon is visible now, there are still a lot of clouds in front of it.", MESSAGE_EVENT_ADVANCE)
	addEvent(chamarFeroxa, 30 * 60 * 1000)
end
