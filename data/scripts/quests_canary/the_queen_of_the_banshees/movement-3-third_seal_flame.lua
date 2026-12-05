-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local thirdSealFlame = MoveEvent()

function thirdSealFlame.onStepIn(creature, item, position, fromPosition)
	local player = creature:getPlayer()
	if not player then
		return true
	end

	if player:getStorageValue(QS["Storage.Quest.U7_2.TheQueenOfTheBanshees.ThirdSeal"]) >= 1 or QC.gsv(QS["Game.switchNum"]) ~= 6 then
		player:teleportTo(fromPosition)
		fromPosition:sendMagicEffect(CONST_ME_TELEPORT)
		return true
	end

	for i = 1, #thirdSealTable.coalBasinPosition do
		local positions = thirdSealTable.coalBasinPosition[i]
		Position(positions):transformItem(1484, 1485)
	end

	for i = 1, #thirdSealTable.switchPosition do
		local positions = thirdSealTable.switchPosition[i]
		Position(positions):transformItem(1945, 1946)
	end

	player:setStorageValue(QS["Storage.Quest.U7_2.TheQueenOfTheBanshees.ThirdSeal"], 1)
	player:setStorageValue(QS["Storage.Quest.U7_2.TheQueenOfTheBanshees.ThirdSealDoor"], 1)
	Game.setStorageValue(QS["Game.switchNum"], 1)
	player:teleportTo({ x = 32271, y = 31857, z = 15 })
	player:getPosition():sendMagicEffect(CONST_ME_TELEPORT)
	return true
end

QC.uid_M(thirdSealFlame, 35015)
thirdSealFlame:type("stepin")
thirdSealFlame:register()
