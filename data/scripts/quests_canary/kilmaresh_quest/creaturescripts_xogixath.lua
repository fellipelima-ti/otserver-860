-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local xogixath = CreatureEvent("XogixathDeath")

function xogixath.onDeath(creature)
	onDeathForDamagingPlayers(creature, function(creature, player)
		if player:getStorageValue(QS["Storage.Quest.U12_20.KilmareshQuest.Twelve.Xogixath"]) == 1 then
			player:setStorageValue(QS["Storage.Quest.U12_20.KilmareshQuest.Twelve.Xogixath"], 2)
		end
	end)
	return true
end

xogixath:register()
