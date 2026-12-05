-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local bigfootPig = Action()
function bigfootPig.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	if target.itemid ~= 35830 then
		return false
	end

	local mushroomCount = player:getStorageValue(QS["Storage.Quest.U9_60.BigfootsBurden.MushroomCount"])
	if player:getStorageValue(QS["Storage.Quest.U9_60.BigfootsBurden.MissionMushroomDigger"]) ~= 1 then
		return false
	end

	if mushroomCount == 3 then
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "The little pig is stuffed and you better return it home.")
		return true
	end

	player:setStorageValue(QS["Storage.Quest.U9_60.BigfootsBurden.MushroomCount"], mushroomCount + 1)
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "The little pig happily eats the truffles.")
	target:transform(35701)
	toPosition:sendMagicEffect(CONST_ME_GROUNDSHAKER)
	return true
end

bigfootPig:id(35828)
bigfootPig:register()
