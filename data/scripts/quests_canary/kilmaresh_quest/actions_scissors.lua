-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local scissors = Action()

function scissors.onUse(player, item, frompos, item2, topos)
	if player:getStorageValue(QS["Storage.Quest.U12_20.KilmareshQuest.Set.Ritual"]) == 1 then
		player:addItem(51327, 1)
		player:setStorageValue(QS["Storage.Quest.U12_20.KilmareshQuest.Set.Ritual"], 2)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You have found a  ritual scissors.")
	else
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Empty.")
	end

	return true
end

QC.uid_A(scissors, uniqueid)
scissors:register()
