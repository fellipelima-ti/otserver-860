-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local config = {
	[15817] = 15705,
	[15818] = 15706,
	[15819] = 15707,
	[15820] = 15708,
}

local bigfootSpores = Action()
function bigfootSpores.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	local spores = config[item.itemid]
	if not spores then
		return false
	end

	local sporeCount = player:getStorageValue(QS["Storage.Quest.U9_60.BigfootsBurden.SporeCount"])
	if sporeCount == 4 or player:getStorageValue(QS["Storage.Quest.U9_60.BigfootsBurden.MissionSporeGathering"]) ~= 1 then
		return false
	end

	if target.itemid ~= spores then
		player:setStorageValue(QS["Storage.Quest.U9_60.BigfootsBurden.SporeCount"], 0)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You have gathered the wrong spores. You ruined your collection.")
		item:transform(35817)
		toPosition:sendMagicEffect(CONST_ME_POFF)
		return true
	end

	player:setStorageValue(QS["Storage.Quest.U9_60.BigfootsBurden.SporeCount"], sporeCount + 1)
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You have gathered the correct spores.")
	item:transform(item.itemid + 1)
	toPosition:sendMagicEffect(CONST_ME_GREEN_RINGS)
	return true
end

bigfootSpores:id(35817, 35818, 35819, 35820)
bigfootSpores:register()
