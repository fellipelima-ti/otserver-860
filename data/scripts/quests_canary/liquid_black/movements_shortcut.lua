-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local enterPosition = { x = 33478, y = 31314, z = 7 }

local shortcut = MoveEvent()

function shortcut.onStepIn(creature, item, toPosition, fromPosition)
	local player = creature:getPlayer()
	if not player then
		return true
	end

	if player:getStorageValue(QS["Storage.Quest.U9_4.LiquidBlackQuest.Visitor"]) >= 4 then
		player:setStorageValue(QS["Storage.Quest.U9_4.LiquidBlackQuest.Visitor"], 5)
		player:teleportTo(enterPosition)
		player:getPosition():sendMagicEffect(CONST_ME_TELEPORT)
	else
		player:teleportTo(fromPosition, true)
		player:getPosition():sendMagicEffect(CONST_ME_TELEPORT)
	end
	return true
end

QC.aid_M(shortcut, 57746)
shortcut:register()
