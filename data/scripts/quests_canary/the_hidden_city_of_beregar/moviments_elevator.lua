-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local setting = {
	[50092] = Position(32612, 31499, 15),
	[50093] = Position(32612, 31499, 14),
}

local elevator = MoveEvent()

function elevator.onStepIn(creature, item, position, fromPosition)
	local player = creature:getPlayer()
	if not player then
		return true
	end

	local teleport = setting[QC.aid_of(item)]
	if not teleport then
		return true
	end

	if player:getStorageValue(QS["Storage.Quest.U8_4.TheHiddenCityOfBeregar.GoingDown"]) == 2 then
		player:teleportTo(teleport)
		player:getPosition():sendMagicEffect(CONST_ME_TELEPORT)
	else
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You don't know how to use this yet.")
	end
	return true
end

elevator:type("stepin")

for index, value in pairs(setting) do
	QC.aid_M(elevator, index)
end

elevator:register()
