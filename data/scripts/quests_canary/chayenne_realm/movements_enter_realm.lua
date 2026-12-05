-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local enterRealm = MoveEvent()

function enterRealm.onStepIn(creature, item, position, fromPosition)
	local player = creature:getPlayer()
	if not player then
		return true
	end

	if QC.aid_of(item) == 55022 then
		if player:getItemCount(34682) >= 1 and player:getLevel() >= 40 then
			player:getPosition():sendMagicEffect(CONST_ME_TELEPORT)
			player:teleportTo(Position(32829, 31451, 8))
			player:getPosition():sendMagicEffect(CONST_ME_TELEPORT)
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You're entering the realm of dreams.")
		else
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You do not have level 40+ or missing the Chayenne's magical key.")
			player:teleportTo(fromPosition, true)
		end
	elseif QC.aid_of(item) == 55024 then
		player:getPosition():sendMagicEffect(CONST_ME_TELEPORT)
		player:teleportTo(Position(33117, 32604, 6))
		player:getPosition():sendMagicEffect(CONST_ME_TELEPORT)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Goodbye, dream traveller...")
	end
	return true
end

enterRealm:type("stepin")
QC.aid_M(enterRealm, 55022, 55024)
enterRealm:register()
