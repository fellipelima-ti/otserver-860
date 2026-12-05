-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local outlawCamp = Action()
function outlawCamp.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	if player:getStorageValue(QS["Storage.Quest.U8_1.TheTravellingTrader.Mission02"]) == 3 then
		if item.itemid == 1223 then
			player:teleportTo(toPosition, true)
			item:transform(item.itemid + 1)
		end
	else
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "The door seems to be sealed against unwanted intruders.")
	end
	return true
end

QC.aid_A(outlawCamp, 1108)
outlawCamp:register()
