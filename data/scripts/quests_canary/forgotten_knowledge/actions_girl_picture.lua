-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local forgottenKnowledgeGirl = Action()
function forgottenKnowledgeGirl.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	if player:getStorageValue(QS["Storage.Quest.U11_02.ForgottenKnowledge.GirlPicture"]) >= 1 then
		return false
	end
	player:setStorageValue(QS["Storage.Quest.U11_02.ForgottenKnowledge.GirlPicture"], 1)
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Seems that an old silver key appears in the drower.")
	item:remove()
	return true
end

forgottenKnowledgeGirl:id(43732)
forgottenKnowledgeGirl:register()
