-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local mirror = Action()

local function revertItem(position, itemId)
	local item = Tile(position):getItemById(itemId)
	if item then
		item:transform(itemId)
	end
end

function mirror.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	if player:getStorageValue(QS["Storage.Quest.U8_1.ToBlindTheEnemy.Questline"]) == 1 then
		if target:getActionId() == 4001 and target.itemid == 7493 then
			local itemToRemove = Tile(toPosition):getItemById(7493)
			if itemToRemove then
				itemToRemove:remove()
				toPosition:sendMagicEffect(CONST_ME_MAGIC_POWDER)
				player:setStorageValue(QS["Storage.Quest.U8_1.ToBlindTheEnemy.Questline"], 2)
				player:say("KABOOM !!", TALKTYPE_MONSTER_SAY, false, player, toPosition)
				addEvent(revertItem, 60 * 1000, toPosition, 132)
				item:remove(1)
			end

			return true
		end
	end

	return onUseMirror(player, item, fromPosition, target, toPosition, isHotkey)
end

mirror:id(2560)
mirror:register()
