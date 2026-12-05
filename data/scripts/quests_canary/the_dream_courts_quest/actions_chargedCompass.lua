-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local wardPosition = Position(32769, 32621, 10)
local storage = QS["Storage.Quest.U12_00.TheDreamCourts.WardStones.PortHopeStone"]
local count = QS["Storage.Quest.U12_00.TheDreamCourts.WardStones.Count"]

local function revertStone(position, on, off)
	local activeStone = Tile(position):getItemById(on)

	if activeStone then
		activeStone:transform(off)
	end
end

local actions_chargedCompass = Action()

function actions_chargedCompass.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	if not player then
		return true
	end

	local tPos = target:getPosition()
	local isInQuest = player:getStorageValue(QS["Storage.Quest.U12_00.TheDreamCourts.UnsafeRelease.Questline"])

	if tPos == wardPosition then
		if isInQuest == 3 and player:getStorageValue(storage) < 1 then
			player:setStorageValue(count, player:getStorageValue(count) + 1)
			player:setStorageValue(storage, 1)
			player:say("The energy is transferred to the rune stone. It glows now!", TALKTYPE_MONSTER_SAY)
			target:getPosition():sendMagicEffect(CONST_ME_THUNDER)
			target:transform(49335)
			item:transform(49291)
			addEvent(revertStone, 1000 * 30, tPos, 33828, 33827)
		end
	end

	return true
end

actions_chargedCompass:id(49294)
actions_chargedCompass:register()
