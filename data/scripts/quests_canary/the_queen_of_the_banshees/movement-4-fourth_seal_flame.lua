-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local fourthSealFlame = MoveEvent()

function fourthSealFlame.onStepIn(creature, item, position, fromPosition)
	local player = creature:getPlayer()
	if not player then
		return true
	end

	if player:getStorageValue(QS["Storage.Quest.U7_2.TheQueenOfTheBanshees.FourthSeal"]) >= 1 then
		player:teleportTo(fromPosition, true)
		return true
	end

	local bloodPos = { x = 32243, y = 31892, z = 14 }
	local tile = Tile(bloodPos)
	if tile then
		local bloodItem = tile:getItemById(2016, 5)
		if not bloodItem then
			player:teleportTo(fromPosition, true)
			fromPosition:sendMagicEffect(CONST_ME_TELEPORT)
			return true
		end
		bloodItem:remove()
	end

	Position(bloodPos):sendMagicEffect(CONST_ME_MAGIC_RED)
	player:setStorageValue(QS["Storage.Quest.U7_2.TheQueenOfTheBanshees.FourthSeal"], 1)
	player:setStorageValue(QS["Storage.Quest.U7_2.TheQueenOfTheBanshees.FourthSealDoor"], 1)
	player:teleportTo({ x = 32261, y = 31849, z = 15 })
	player:getPosition():sendMagicEffect(CONST_ME_MAGIC_RED)
	return true
end

fourthSealFlame:type("stepin")
QC.uid_M(fourthSealFlame, 35016)
fourthSealFlame:register()
