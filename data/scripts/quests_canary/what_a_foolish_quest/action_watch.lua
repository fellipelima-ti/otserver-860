-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local targetDestination = {
	Position(32659, 31853, 13),
	Position(32646, 31903, 3),
}

local whatFoolishWatch = Action()
function whatFoolishWatch.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	if player:getStorageValue(QS["Storage.Quest.U8_1.WhatAFoolishQuest.Questline"]) ~= 11 then
		return false
	end

	local playerPos = player:getPosition()
	if not table.contains(targetDestination, playerPos) then
		return false
	end

	local destination = playerPos == targetDestination[2] and targetDestination[1] or targetDestination[2]
	if destination.z == 6 then
		item:remove()
	end

	player:teleportTo(destination)
	destination:sendMagicEffect(CONST_ME_TELEPORT)
	player:say("You are travelling in time", TALKTYPE_MONSTER_SAY)
	return true
end

-- FolgaOt: o relogio ja tem script: a quest roda antes dele (data/scripts/lib/acoes_quest.lua)
folgaotAcaoQuest({2036}, whatFoolishWatch.onUse)
