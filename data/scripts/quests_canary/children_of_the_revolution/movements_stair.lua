-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local stairsPosition = Position(33265, 31116, 7)

local function revertStairs()
	Tile(stairsPosition):getItemById(9197):transform(3219)
end

local stair = MoveEvent()

function stair.onStepIn(creature, item, position, fromPosition)
	local player = creature:getPlayer()
	if not player then
		return true
	end

	-- check if going upstairs
	if not Tile(position):getItemById(3687) then
		return true
	end

	local stairs = Tile(stairsPosition):getItemById(3219)
	if stairs then
		stairs:transform(9197)
		addEvent(revertStairs, 5 * 30 * 1000)
	end

	player:say("The area around the gate is suspiciously quiet, you have a bad feeling about this.", TALKTYPE_MONSTER_SAY)
	if player:getStorageValue(QS["Storage.Quest.U8_54.ChildrenOfTheRevolution.Mission05"]) == 1 then
		--Questlog, Children of the Revolution 'Mission 5: Phantom Army'
		player:setStorageValue(QS["Storage.Quest.U8_54.ChildrenOfTheRevolution.Mission05"], 2)
	end
	return true
end

stair:type("stepin")
QC.uid_M(stair, 3169)
stair:register()
