-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local coruja = Action()

function coruja.onUse(player, item, frompos, item2, topos)
	if player:getStorageValue(QS["Storage.Quest.U12_20.KilmareshQuest.Nine.Owl"]) == 1 then
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You discover an owl resting in a tree. Thats special, because you have never seen an owl in all of Kilmaresh.")
		player:setStorageValue(QS["Storage.Quest.U12_20.KilmareshQuest.Nine.Owl"], 2)
	else
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Sorry")
	end
	return true
end

QC.uid_A(coruja, 57525)
coruja:register()
