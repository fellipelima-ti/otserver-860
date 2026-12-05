-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local tumuloerro = Action()

function tumuloerro.onUse(player, item, frompos, item2, topos)
	if player:getStorageValue(QS["Storage.Quest.U12_20.KilmareshQuest.Thirteen.Presente"]) == 1 then
		-- player:setStorageValue(QS["Storage.Quest.U12_20.KilmareshQuest.Treze.Presente"], 2)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "The grave is empty. Nothing than gaping void.")
	else
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Empty.")
	end

	return true
end

QC.uid_A(tumuloerro, 57544)
tumuloerro:register()
