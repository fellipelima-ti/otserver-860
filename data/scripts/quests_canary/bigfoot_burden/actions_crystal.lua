-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local function returnCrystal(position, id)
	local tile = Tile(position):getItemById(35800)
	if tile then
		tile:transform(id)
	end
end

local bigfootCrystal = Action()
function bigfootCrystal.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	if not target or type(target) ~= "userdata" or not target:isItem() then
		return false
	end

	local repairedCount = player:getStorageValue(QS["Storage.Quest.U9_60.BigfootsBurden.RepairedCrystalCount"])
	if repairedCount == 5 or player:getStorageValue(QS["Storage.Quest.U9_60.BigfootsBurden.MissionCrystalKeeper"]) ~= 1 then
		return false
	end

	if target.itemid == 35796 or target.itemid == 35712 then
		player:setStorageValue(QS["Storage.Quest.U9_60.BigfootsBurden.RepairedCrystalCount"], repairedCount + 1)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You have repaired a damaged crystal!")
		addEvent(returnCrystal, math.random(50, 140) * 1000, toPosition, target.itemid)
		target:transform(35800)
		toPosition:sendMagicEffect(CONST_ME_ENERGYAREA)
	else
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "This is no damaged crystal!")
	end
	return true
end

bigfootCrystal:id(35703)
bigfootCrystal:register()
