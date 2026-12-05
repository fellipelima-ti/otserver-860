-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local yielothaxKill = CreatureEvent("YielothaxDeath")
function yielothaxKill.onDeath(creature)
	setGlobalStorageValue(673003, getGlobalStorageValue(673003) + 1)
	return true
end

yielothaxKill:register()
