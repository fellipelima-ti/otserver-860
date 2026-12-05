-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local lizardNobleKill = CreatureEvent("LizardNobleDeath")
function lizardNobleKill.onDeath(creature, _corpse, _lastHitKiller, mostDamageKiller)
	onDeathForParty(creature, mostDamageKiller, function(creature, player)
		local storage = player:getStorageValue(QS["Storage.Quest.U8_6.WrathOfTheEmperor.Mission07"])
		if storage >= 0 and storage < 6 then
			player:setStorageValue(QS["Storage.Quest.U8_6.WrathOfTheEmperor.Mission07"], math.max(1, storage) + 1)
		end
	end)
	return true
end

lizardNobleKill:register()
