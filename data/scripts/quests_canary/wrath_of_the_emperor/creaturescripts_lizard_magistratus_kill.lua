-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local lizardMagistratusKill = CreatureEvent("LizardMagistratusDeath")
function lizardMagistratusKill.onDeath(creature, _corpse, _lastHitKiller, mostDamageKiller)
	onDeathForParty(creature, mostDamageKiller, function(creature, player)
		local storage = player:getStorageValue(QS["Storage.Quest.U8_6.WrathOfTheEmperor.Mission06"])
		if storage >= 0 and storage < 5 then
			player:setStorageValue(QS["Storage.Quest.U8_6.WrathOfTheEmperor.Mission06"], math.max(1, storage) + 1)
		end
	end)
	return true
end

lizardMagistratusKill:register()
