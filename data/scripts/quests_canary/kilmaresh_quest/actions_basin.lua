-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local basin = Action()

function basin.onUse(player, item, frompos, item2, topos)
	if player:getStorageValue(QS["Storage.Quest.U12_20.KilmareshQuest.Tem.Bleeds"]) == 1 then
		player:addItem(51431, 1)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You find a golden symbol at the bottom of the blood-filled basin.")
		player:setStorageValue(QS["Storage.Quest.U12_20.KilmareshQuest.Eleven.Basin"], 1)
	else
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Sorry")
	end
	return true
end

QC.uid_A(basin, 57527)
basin:register()
