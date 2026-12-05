-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local chests = {
	[1002] = { itemid = 3389, count = 1 },
	[1003] = { itemid = 8077, count = 1 },
	[1004] = { itemid = 14768, count = 1 },
	[1005] = { itemid = 14769, count = 1 },
}

local demonOakChest = Action()
function demonOakChest.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	if chests[QC.uid_of(item)] then
		if player:getStorageValue(QS["Storage.Quest.U8_2.TheDemonOak.Done"]) ~= 2 then
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "It's empty.")
			return true
		end

		local chest = chests[QC.uid_of(item)]
		local itemType = ItemType(chest.itemid)
		if itemType then
			local article = itemType:getArticle()
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You have found " .. (#article > 0 and article .. " " or "") .. itemType:getName() .. ".")
		end

		player:addItem(chest.itemid, chest.count)
		player:setStorageValue(QS["Storage.Quest.U8_2.TheDemonOak.Done"], 3)
	end
	return true
end

for unique, itemInfo in pairs(chests) do
	QC.uid_A(demonOakChest, unique)
end

demonOakChest:register()
