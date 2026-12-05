-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local function revertBone(position, itemId, transformId)
	local item = Tile(position):getItemById(itemId)
	if item then
		item:transform(transformId)
	end
end

local lowerRoshamuulBone = Action()
function lowerRoshamuulBone.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	local rand = math.random(1, 100)
	if item.itemid == 40179 then
		if rand <= 20 then
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Amidst the pile of various bones you find  large, hollow part, similar to a pipe.")
			player:addItem(40055, 1)
			item:transform(11253, 40179)
			addEvent(revertBone, 120000, toPosition, 10336, 20179)
			toPosition:sendMagicEffect(3)
		else
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You ransack the pile but fail to find any useful parts.")
			item:transform(11253, 40179)
			addEvent(revertBone, 120000, toPosition, 10336, 20179)
			toPosition:sendMagicEffect(3)
			doSummonCreature("Guzzlemaw", toPosition)
		end
	end
end

lowerRoshamuulBone:id(40179)
lowerRoshamuulBone:register()
