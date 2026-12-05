-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local bigfootStone = Action()
function bigfootStone.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	if player:getStorageValue(QS["Storage.Quest.U9_60.BigfootsBurden.GrindstoneStatus"]) == 1 or player:getStorageValue(QS["Storage.Quest.U9_60.BigfootsBurden.MissionGrindstoneHunt"]) ~= 1 then
		return false
	end

	toPosition:sendMagicEffect(CONST_ME_HITBYFIRE)
	item:transform(35824)

	if math.random(15) <= 12 then
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You had no luck this time.")
		return true
	end

	player:setStorageValue(QS["Storage.Quest.U9_60.BigfootsBurden.GrindstoneStatus"], 1)
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Your skill allowed you to grab a whetstone before the stone sinks into lava.")
	player:addItem(35826, 1)
	return true
end

bigfootStone:id(35825)
bigfootStone:register()
