-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local forgottenKnowledgeFount = Action()
function forgottenKnowledgeFount.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	if player:getStorageValue(QS["Storage.Quest.U11_02.ForgottenKnowledge.Phial"]) >= 1 then
		return false
	end
	player:addItem(43810)
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "A phial of fresh pond water. It looks crystal clear and sparkles a little.")
	player:setStorageValue(QS["Storage.Quest.U11_02.ForgottenKnowledge.Phial"], 1)
	return true
end

forgottenKnowledgeFount:id(45135, 45136, 45137, 45138)
forgottenKnowledgeFount:register()
