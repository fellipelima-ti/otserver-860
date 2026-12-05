-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local setting = {
	[19049] = { position = Position(33657, 31658, 8) }, --Entrance
}

local accessDepot = MoveEvent()

function accessDepot.onStepIn(creature, item, position, fromPosition)
	local player = creature:getPlayer()
	if not player then
		return true
	end

	local portal = setting[QC.aid_of(item)]
	if portal then
		player:teleportTo(portal.position)
	end
	return true
end

accessDepot:type("stepin")
QC.aid_M(accessDepot, 19049)
accessDepot:register()
