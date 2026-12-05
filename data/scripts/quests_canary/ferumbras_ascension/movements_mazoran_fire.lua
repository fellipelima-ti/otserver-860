-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local mazoranFire = MoveEvent()

function mazoranFire.onStepIn(creature, item, position, fromPosition)
	local player = creature:getPlayer()
	if not player then
		return true
	end

	doTargetCombatHealth(0, player, COMBAT_FIREDAMAGE, -1000, -1000, CONST_ME_HITBYFIRE)
	return true
end

mazoranFire:type("stepin")
QC.aid_M(mazoranFire, 34200)
mazoranFire:register()
