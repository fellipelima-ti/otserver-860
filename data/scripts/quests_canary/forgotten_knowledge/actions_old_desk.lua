-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local forgottenKnowledgeOldDesk = Action()
function forgottenKnowledgeOldDesk.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	if player:getStorageValue(QS["Storage.Quest.U11_02.ForgottenKnowledge.SilverKey"]) >= 1 then
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You already get an old silver key.")
		return true
	end
	if player:getStorageValue(QS["Storage.Quest.U11_02.ForgottenKnowledge.GirlPicture"]) >= 1 then
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You find an old silver key inside of the drower.")
		player:addItem(43733, true, true)
		player:setStorageValue(QS["Storage.Quest.U11_02.ForgottenKnowledge.SilverKey"], 1)
		return true
	end
	if player:getStorageValue(QS["Storage.Quest.U11_02.ForgottenKnowledge.OldDesk"]) >= 1 then
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You already get an old note.")
		return true
	end
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "As you open the drower a ghostly apparition shortly appears hovering over the desk. You find an old note inside of the drower.")
	player:addItem(43731, true, true)
	player:setStorageValue(QS["Storage.Quest.U11_02.ForgottenKnowledge.OldDesk"], 1)
	return true
end

QC.aid_A(forgottenKnowledgeOldDesk, 24875)
forgottenKnowledgeOldDesk:register()
