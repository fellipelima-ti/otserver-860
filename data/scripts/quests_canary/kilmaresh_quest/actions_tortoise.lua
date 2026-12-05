-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local tortoise = Action()

function tortoise.onUse(player, item, frompos, item2, topos)
	if player:getStorageValue(QS["Storage.Quest.U12_20.KilmareshQuest.Thirteen.Presente"]) == 1 then
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Tortoise.")
		player:addItem(51445, 1)
		player:setStorageValue(QS["Storage.Quest.U12_20.KilmareshQuest.Thirteen.Presente"], 2)
	else
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "The tortoise nest empty.")
	end

	return true
end

QC.uid_A(tortoise, 57528)
tortoise:register()
