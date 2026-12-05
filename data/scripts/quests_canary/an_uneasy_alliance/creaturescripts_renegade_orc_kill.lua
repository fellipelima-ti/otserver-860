-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local renegadeOrcKill = CreatureEvent("RenegadeOrcDeath")

function renegadeOrcKill.onDeath(creature)
	onDeathForDamagingPlayers(creature, function(creature, player)
		if player:getStorageValue(QS["Storage.Quest.U8_54.AnUneasyAlliance.QuestDoor"]) == 0 then
			player:setStorageValue(QS["Storage.Quest.U8_54.AnUneasyAlliance.QuestDoor"], 1)
		end
	end)

	return true
end

renegadeOrcKill:register()
