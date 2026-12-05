-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local blackKnightKill = CreatureEvent("BlackKnightDeath")

function blackKnightKill.onDeath(creature)
	onDeathForDamagingPlayers(creature, function(creature, player)
		if player:getStorageValue(QS["Storage.Quest.U8_1.SecretService.AVINMission04"]) == 1 then
			player:setStorageValue(QS["Storage.Quest.U8_1.SecretService.AVINMission04"], 2)
		end
	end)

	return true
end

blackKnightKill:register()
