-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local gravediggerSacrifice = Action()
function gravediggerSacrifice.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	if player:getStorageValue(QS["Storage.Quest.U10_10.TheGravediggerOfDrefia.Mission74"]) == 1 and player:getStorageValue(QS["Storage.Quest.U10_10.TheGravediggerOfDrefia.Mission75"]) < 1 then
		local skullItem = Tile(Position(33015, 32418, 11)):getItemById(39160)
		if skullItem then
			skullItem:remove()
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "The scroll burns to dust. The magic stutters. Omrabas' soul flees to his old hideaway.")
			player:removeItem(38934, 1)
			player:setStorageValue(QS["Storage.Quest.U10_10.TheGravediggerOfDrefia.Mission75"], 1)
			Game.createMonster("Chicken", Position(33015, 32418, 11))
		end
	end
	return true
end

gravediggerSacrifice:id(38934)
gravediggerSacrifice:register()
