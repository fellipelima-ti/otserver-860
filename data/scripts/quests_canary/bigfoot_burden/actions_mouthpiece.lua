-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local bigfootPiece = Action()
function bigfootPiece.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	if player:getStorageValue(QS["Storage.Quest.U9_60.BigfootsBurden.Mouthpiece"]) ~= os.time() then
		player:addItem(40057, 1)
		player:setStorageValue(QS["Storage.Quest.U9_60.BigfootsBurden.Mouthpiece"], os.time() + configManager.getNumber(configKeys.BOSS_DEFAULT_TIME_TO_FIGHT_AGAIN))
	else
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "It is empty.")
	end
	return true
end

QC.uid_A(bigfootPiece, 9307)
bigfootPiece:register()
