-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local mageDeath = CreatureEvent("MageDeath")
function mageDeath.onDeath(creature, corpse, killer, mostDamageKiller, lastHitUnjustified)
	return Mage_onDeath(creature, corpse, killer, mostDamageKiller, lastHitUnjustified)
end

mageDeath:register()
