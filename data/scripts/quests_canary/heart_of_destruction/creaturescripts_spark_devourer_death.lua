-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local sparkDevourerDeath = CreatureEvent("SparkDevourerDeath")
function sparkDevourerDeath.onDeath(creature)
	sparkSpawnCount = sparkSpawnCount + 1
	return true
end

sparkDevourerDeath:register()
