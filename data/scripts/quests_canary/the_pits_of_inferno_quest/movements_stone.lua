-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local stone = MoveEvent()

function stone.onStepIn(creature, item, position, fromPosition)
	local player = creature:getPlayer()
	if not player then
		return true
	end

	local stonePosition = Position(32849, 32282, 10)
	local stoneItem = Tile(stonePosition):getItemById(1304)
	local leverItem = Tile(Position(32850, 32268, 10)):getItemById(1946)
	if not stoneItem and leverItem then
		Game.createItem(1304, 1, stonePosition)
		leverItem:transform(1945)
		player:say("You hear a rumbling from far away.", TALKTYPE_MONSTER_SAY, false, player)
	end
	return true
end

stone:type("stepin")
QC.aid_M(stone, 4001)
stone:register()
