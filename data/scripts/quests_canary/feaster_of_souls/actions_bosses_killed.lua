-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local bosses = {
	["the fear feaster"] = { storage = QS["Storage.Quest.U12_30.FeasterOfSouls.FearFeasterKilled"] },
	["the dread maiden"] = { storage = QS["Storage.Quest.U12_30.FeasterOfSouls.DreadMaidenKilled"] },
	["the unwelcome"] = { storage = QS["Storage.Quest.U12_30.FeasterOfSouls.UnwelcomeKilled"] },
	["the pale worm"] = { storage = QS["Storage.Quest.U12_30.FeasterOfSouls.PaleWormKilled"] },
}

local bossesFeasterOfSouls = CreatureEvent("FeasterOfSoulsBossDeath")
function bossesFeasterOfSouls.onDeath(creature)
	local bossConfig = bosses[creature:getName():lower()]
	if not bossConfig then
		return true
	end
	onDeathForDamagingPlayers(creature, function(creature, player)
		if bossConfig.storage then
			player:setStorageValue(bossConfig.storage, 1)
		end
	end)
	return true
end

bossesFeasterOfSouls:register()
