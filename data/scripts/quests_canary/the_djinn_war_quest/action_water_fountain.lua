-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local action_water_fountain = Action()

function action_water_fountain.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	if player:getStorageValue(QS["Storage.Quest.U7_4.DjinnWar.EfreetFaction.Mission02"]) ~= 1 then
		return true
	end

	Game.createItem(2346, 1, fromPosition)
	player:setStorageValue(QS["Storage.Quest.U7_4.DjinnWar.EfreetFaction.Mission02"], 2)
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You have found a tear of daraman.")
	return true
end

QC.aid_A(action_water_fountain, 12105)
action_water_fountain:register()
