-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local enterPosition = { x = 33446, y = 31288, z = 14 }

local quickAccess = MoveEvent()

function quickAccess.onStepIn(creature, item, toPosition, fromPosition)
	local player = creature:getPlayer()
	if not player then
		return true
	end

	if player:getStorageValue(QS["Storage.Quest.U9_4.LiquidBlackQuest.Visitor"]) >= 4 then
		player:teleportTo(enterPosition)
		player:getPosition():sendMagicEffect(CONST_ME_TELEPORT)
	else
		player:teleportTo(fromPosition, true)
		player:getPosition():sendMagicEffect(CONST_ME_TELEPORT)
	end
	return true
end

QC.aid_M(quickAccess, 57747)
quickAccess:register()
