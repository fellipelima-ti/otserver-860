-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local darkCorpse = Action()

function darkCorpse.onUse(player)
	if player:getStorageValue(QS["Storage.Quest.U10_50.DarkTrails.Mission14"]) == 1 then
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Quandon has been murdered! You should report to Sholley about it!.")
		player:setStorageValue(QS["Storage.Quest.U10_50.DarkTrails.Mission14"], 2)
	elseif player:getStorageValue(QS["Storage.Quest.U10_50.DarkTrails.Mission14"]) == 2 then
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "This is empty!")
	end
	return true
end

QC.uid_A(darkCorpse, 20001)
darkCorpse:register()
