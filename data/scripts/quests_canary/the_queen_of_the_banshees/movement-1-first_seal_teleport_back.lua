-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local teleportBack = MoveEvent()

function teleportBack.onStepIn(creature, item, position, fromPosition)
	local player = creature:getPlayer()
	if QC.aid_of(item) ~= 25019 or not player then
		return true
	end

	player:teleportTo({ x = 32266, y = 31886, z = 12 })
	return true
end

QC.aid_M(teleportBack, 25019)
teleportBack:register()
