-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local forgottenKnowledgeSecret = Action()
function forgottenKnowledgeSecret.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	if QC.aid_of(item) == 24877 then
		player:teleportTo(Position(32891, 31620, 10))
		return true
	end
	if not player:getItemById(43738, true) then
		return false
	end
	if player:getStorageValue(QS["Storage.Quest.U11_02.ForgottenKnowledge.SilverKey"]) < 1 or not player:getItemById(43733, true) then
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You don't have the fitting key.")
		return true
	end
	player:teleportTo(Position(32924, 31637, 14))
	return true
end

QC.aid_A(forgottenKnowledgeSecret, 24876, 24877)
forgottenKnowledgeSecret:register()
