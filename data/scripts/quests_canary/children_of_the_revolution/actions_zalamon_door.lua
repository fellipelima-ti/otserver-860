-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local TheNewFrontier = QSTabela("Storage.Quest.U8_54.TheNewFrontier")

local childrenZalamon = Action()

function childrenZalamon.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	if player:getStorageValue(TheNewFrontier.Mission08) >= 2 and player:getStorageValue(QS["Storage.Quest.U8_6.WrathOfTheEmperor.Mission11"]) < 2 then
		if item.itemid == 10791 then
			player:teleportTo(toPosition, true)
			item:transform(item.itemid + 1)
		end
	else
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "The door seems to be sealed against unwanted intruders.")
	end
	return true
end

QC.uid_A(childrenZalamon, 3170)
childrenZalamon:register()
