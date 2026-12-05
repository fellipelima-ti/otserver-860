-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local gravediggerBrain = Action()
function gravediggerBrain.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	local rightbrain = Tile(Position(33025, 32332, 10))
	local leftbrain = Tile(Position(33020, 32332, 10))
	if player:getStorageValue(QS["Storage.Quest.U10_10.TheGravediggerOfDrefia.Mission08"]) == 1 and player:getStorageValue(QS["Storage.Quest.U10_10.TheGravediggerOfDrefia.Mission09"]) < 1 then
		if leftbrain:getItemById(10576) and rightbrain:getItemById(10576) then
			player:setStorageValue(QS["Storage.Quest.U10_10.TheGravediggerOfDrefia.Mission09"], 1)
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "<brzzl> <frzzp> <fsssh>")
			leftbrain:getItemById(10576):remove()
			rightbrain:getItemById(10576):remove()
			Game.createItem(39078, 1, Position(33022, 32332, 10))
		else
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "No brains")
		end
	else
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You have already got your brain")
	end
	return true
end

QC.aid_A(gravediggerBrain, 4631)
gravediggerBrain:register()
