-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local bragrumol = CreatureEvent("BragrumolDeath")

function bragrumol.onDeath(creature)
	onDeathForDamagingPlayers(creature, function(creature, player)
		if player:getStorageValue(QS["Storage.Quest.U12_20.KilmareshQuest.Twelve.Bragrumol"]) == 1 then
			player:setStorageValue(QS["Storage.Quest.U12_20.KilmareshQuest.Twelve.Bragrumol"], 2)
		end
	end)
	return true
end

bragrumol:register()
