-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local gravediggerCaixa = Action()
function gravediggerCaixa.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	if player:getStorageValue(QS["Storage.Quest.U10_10.TheGravediggerOfDrefia.Mission67"]) == 1 and player:getStorageValue(QS["Storage.Quest.U10_10.TheGravediggerOfDrefia.Mission68"]) < 1 then
		player:setStorageValue(QS["Storage.Quest.U10_10.TheGravediggerOfDrefia.Mission68"], 1)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You have found an incantation fragment.")
		player:addItem(38933, 1)
	end
	return true
end

QC.uid_A(gravediggerCaixa, 4663)
gravediggerCaixa:register()
