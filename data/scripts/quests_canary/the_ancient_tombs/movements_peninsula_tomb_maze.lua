-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local peninsulaTombMaze = MoveEvent()

function peninsulaTombMaze.onStepIn(creature, item, position, fromPosition)
	local player = creature:getPlayer()
	if not player then
		return true
	end

	player:teleportTo(fromPosition, true)
	player:getPosition():sendMagicEffect(CONST_ME_TELEPORT)
	return true
end

peninsulaTombMaze:type("stepin")
QC.aid_M(peninsulaTombMaze, 12101)
peninsulaTombMaze:register()
