-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local mozradek = CreatureEvent("MozradekDeath")

function mozradek.onDeath(creature)
	onDeathForDamagingPlayers(creature, function(creature, player)
		if player:getStorageValue(QS["Storage.Quest.U12_20.KilmareshQuest.Twelve.Mozradek"]) == 1 then
			player:setStorageValue(QS["Storage.Quest.U12_20.KilmareshQuest.Twelve.Mozradek"], 2)
		end
	end)
	return true
end

mozradek:register()
