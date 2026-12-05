-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local lyre = Action()

function lyre.onUse(player, item, frompos, item2, topos)
	if player:getStorageValue(QS["Storage.Quest.U12_20.KilmareshQuest.Thirteen.Lyre"]) == 2 then
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You have found Lyre.")
		player:addItem(51447, 1)
		player:setStorageValue(QS["Storage.Quest.U12_20.KilmareshQuest.Thirteen.Lyre"], 3)
	else
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "The bag can not be opened.")
	end

	return true
end

QC.uid_A(lyre, 57529)
lyre:register()
