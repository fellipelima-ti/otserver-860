-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local rope = MoveEvent()

function rope.onStepIn(creature, item, position, fromPosition)
	local player = creature:getPlayer()
	if not player then
		return true
	end

	if player:getStorageValue(QS["Storage.EdronRopeQuest"]) >= os.time() then
		return true
	end

	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "In this cave there is a rope. It once belonged to a wanderer who was stuck. Only take it if you're stuck as well.")
	player:setStorageValue(QS["Storage.EdronRopeQuest"], os.time() + 30)
	return true
end

rope:type("stepin")
QC.aid_M(rope, 4254)
rope:register()
