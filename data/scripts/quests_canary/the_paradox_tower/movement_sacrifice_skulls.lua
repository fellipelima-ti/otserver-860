-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local positions = {
	{ x = 32563, y = 31957, z = 1 },
	{ x = 32565, y = 31957, z = 1 },
	{ x = 32567, y = 31957, z = 1 },
	{ x = 32569, y = 31957, z = 1 },
}

local sacrificeSkulls = MoveEvent()

function sacrificeSkulls.onStepIn(creature, item, position, fromPosition)
	local player = creature:getPlayer()
	if not player then
		return true
	end

	for i = 1, #positions do
		local tile = Tile(positions[i])
		if not tile or not tile:getItemById(2229) then
			return true
		end
	end

	if player:getStorageValue(QS["FirstParadoxAcess"]) < 1 then
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "One of the toxic salt seas in Krailos carries fresh and clean water again. The ogres' water supply is ensured for now")
		player:setStorageValue(QS["FirstParadoxAcess"], 1)
	end

	for i = 1, #positions do
		local skull = Tile(positions[i]):getItemById(2229)
		if skull then
			Game.createItem(1490, 1, positions[i])
			skull:remove(1)
		end
	end

	player:teleportTo({ x = 32479, y = 31923, z = 7 })
	return true
end

QC.uid_M(sacrificeSkulls, 25012)
sacrificeSkulls:register()
