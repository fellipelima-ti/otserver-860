-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local function revertRoot(position, itemId, transformId)
	local item = Tile(position):getItemById(itemId)
	if item then
		item:transform(transformId)
	end
end

local toTakeRoots = Action()
function toTakeRoots.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	local rand = math.random(1, 100)
	if item.itemid == 41104 then
		if rand <= 50 then
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You successfully harvest some juicy roots.")
			player:addItem(41291, 1)
			item:transform(item.itemid + 2)
			addEvent(revertRoot, 120000, toPosition, 21106, 21104)
			toPosition:sendMagicEffect(CONST_ME_GREEN_RINGS)
			if player:getStorageValue(QS["Storage.Quest.U10_50.OramondQuest.QuestLine"]) <= 0 then
				player:setStorageValue(QS["Storage.Quest.U10_50.OramondQuest.QuestLine"], 1)
			end
			if player:getStorageValue(QS["Storage.Quest.U10_50.OramondQuest.ToTakeRoots.Mission"]) <= 0 then
				player:setStorageValue(QS["Storage.Quest.U10_50.OramondQuest.ToTakeRoots.Mission"], 1)
			end
			player:setStorageValue(QS["Storage.Quest.U10_50.OramondQuest.ToTakeRoots.Count"], player:getStorageValue(QS["Storage.Quest.U10_50.OramondQuest.ToTakeRoots.Count"]) > 0 and player:getStorageValue(QS["Storage.Quest.U10_50.OramondQuest.ToTakeRoots.Count"]) + 1 or 1)
		else
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Your harvesting attempt destroyed more of the juicy roots than you could salvage.")
			item:transform(item.itemid + 2)
			addEvent(revertRoot, 120000, toPosition, 21106, 21104)
			toPosition:sendMagicEffect(CONST_ME_GREEN_RINGS)
		end
	elseif item.itemid == 41105 then
		if rand <= 50 then
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You successfully harvest some juicy roots.")
			player:addItem(41291, 1)
			item:transform(item.itemid + 2)
			addEvent(revertRoot, 120000, toPosition, 21107, 21105)
			toPosition:sendMagicEffect(CONST_ME_GREEN_RINGS)
			if player:getStorageValue(QS["Storage.Quest.U10_50.OramondQuest.QuestLine"]) <= 0 then
				player:setStorageValue(QS["Storage.Quest.U10_50.OramondQuest.QuestLine"], 1)
			end
			if player:getStorageValue(QS["Storage.Quest.U10_50.OramondQuest.ToTakeRoots.Mission"]) <= 0 then
				player:setStorageValue(QS["Storage.Quest.U10_50.OramondQuest.ToTakeRoots.Mission"], 1)
			end
			player:setStorageValue(QS["Storage.Quest.U10_50.OramondQuest.ToTakeRoots.Count"], player:getStorageValue(QS["Storage.Quest.U10_50.OramondQuest.ToTakeRoots.Count"]) > 0 and player:getStorageValue(QS["Storage.Quest.U10_50.OramondQuest.ToTakeRoots.Count"]) + 1 or 1)
		else
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Your harvesting attempt destroyed more of the juicy roots than you could salvage.")
			item:transform(item.itemid + 2)
			addEvent(revertRoot, 120000, toPosition, 21107, 21105)
			toPosition:sendMagicEffect(CONST_ME_GREEN_RINGS)
		end
	elseif item.itemid == 41106 or item.itemid == 41107 then
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "This root has already been harvested, nothing to gain here.")
	end
	return true
end

toTakeRoots:id(41104, 41105, 41106, 41107)
toTakeRoots:register()
