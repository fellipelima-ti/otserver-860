-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local hoist = MoveEvent()

function hoist.onStepIn(creature, item, position, fromPosition)
	local player = creature:getPlayer()
	if not player then
		return true
	end

	if player:getStorageValue(QS["Storage.Quest.U8_0.TheIceIslands.FormorgarMinesHoistSkeleton"]) ~= 1 or player:getStorageValue(QS["Storage.Quest.U8_0.TheIceIslands.FormorgarMinesHoistChest"]) ~= 1 then
		player:teleportTo(fromPosition)
		player:getPosition():sendMagicEffect(CONST_ME_POFF)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You must first find the hoist instruction before using it.")
		return true
	end

	if table.contains({ 6120, 2177 }, QC.uid_of(item)) then
		player:teleportTo(Position(32157, 31125, 10))
	elseif QC.uid_of(item) == 3060 then
		if Tile(Position(32156, 31125, 10)):getItemById(1945) then
			player:teleportTo(Position(32157, 31125, 11))
		else
			player:teleportTo(Position(32157, 31125, 9))
		end
	end
	player:getPosition():sendMagicEffect(CONST_ME_TELEPORT)
	return true
end

hoist:type("stepin")
QC.uid_M(hoist, 3059, 3060, 3061)
hoist:register()
