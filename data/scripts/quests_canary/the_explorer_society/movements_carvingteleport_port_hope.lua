-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local destination = {
	[25018] = { position = Position(32498, 31622, 6) },
	[25019] = { position = Position(32665, 32735, 6) },
}

local carvingTeleportPortHope = MoveEvent()

function carvingTeleportPortHope.onStepIn(creature, item, position, fromPosition)
	local player = creature:getPlayer()
	if not player then
		return
	end

	local carvingTP = destination[QC.uid_of(item)]
	if not carvingTP then
		return
	end

	if player:getStorageValue(QS["Storage.Quest.U7_6.ExplorerSociety.TheAstralPortals"]) >= 56 and player:getStorageValue(QS["Storage.Quest.U7_6.ExplorerSociety.QuestLine"]) >= 56 and player:removeItem(5022, 1) then
		player:getPosition():sendMagicEffect(CONST_ME_TELEPORT)
		player:teleportTo(carvingTP.position)
		player:getPosition():sendMagicEffect(CONST_ME_TELEPORT)
	else
		player:getPosition():sendMagicEffect(CONST_ME_POFF)
		player:teleportTo(fromPosition)
	end
	return true
end

carvingTeleportPortHope:type("stepin")

for index, value in pairs(destination) do
	QC.uid_M(carvingTeleportPortHope, index)
end

carvingTeleportPortHope:register()
