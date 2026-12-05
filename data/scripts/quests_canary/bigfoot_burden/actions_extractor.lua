-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local bigfootExtractor = Action()
function bigfootExtractor.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	local extractedCount = player:getStorageValue(QS["Storage.Quest.U9_60.BigfootsBurden.ExtractedCount"])
	if extractedCount == 7 or player:getStorageValue(QS["Storage.Quest.U9_60.BigfootsBurden.MissionRaidersOfTheLostSpark"]) ~= 1 then
		return false
	end

	if target.itemid == 36197 then
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "This body is not ready yet.")
		return true
	end

	if target.itemid ~= 36194 then
		return false
	end

	player:setStorageValue(QS["Storage.Quest.U9_60.BigfootsBurden.ExtractedCount"], math.max(0, extractedCount) + 1)
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You gathered a spark.")
	target:transform(36195)
	toPosition:sendMagicEffect(CONST_ME_ENERGYHIT)
	return true
end

bigfootExtractor:id(35696)
bigfootExtractor:register()
