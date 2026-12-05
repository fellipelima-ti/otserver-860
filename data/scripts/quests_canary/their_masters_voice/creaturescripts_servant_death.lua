-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local servantDeath = CreatureEvent("ServantDeath")
function servantDeath.onDeath(creature, corpse, killer, mostDamageKiller, lastHitUnjustified)
	return Servant_onDeath(creature, corpse, killer, mostDamageKiller, lastHitUnjustified)
end

servantDeath:register()
