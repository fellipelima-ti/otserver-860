-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local function revertItem(position, itemId, transformId)
	local item = Tile(position):getItemById(itemId)
	if item then
		item:transform(transformId)
	end
end

local function activeBasin(position)
	local basinOne = Tile(Position(position.x - 1, position.y - 2, position.z)):getItemById(12450)
	local basinTwo = Tile(Position(position.x, position.y - 2, position.z)):getItemById(12451)
	local basinThree = Tile(Position(position.x - 1, position.y - 1, position.z)):getItemById(12452)
	local basinFour = Tile(Position(position.x, position.y - 1, position.z)):getItemById(12453)
	if not basinOne or not basinTwo or not basinThree or not basinFour then
		return false
	end
	basinOne:transform(39092)
	basinTwo:transform(39093)
	basinThree:transform(39094)
	basinFour:transform(39095)
end

local function revertBasin(position)
	local basinOne = Tile(Position(position.x - 1, position.y - 2, position.z)):getItemById(39092)
	local basinTwo = Tile(Position(position.x, position.y - 2, position.z)):getItemById(39093)
	local basinThree = Tile(Position(position.x - 1, position.y - 1, position.z)):getItemById(39094)
	local basinFour = Tile(Position(position.x, position.y - 1, position.z)):getItemById(39095)
	if not basinOne or not basinTwo or not basinThree or not basinFour then
		return false
	end
	basinOne:transform(12450)
	basinTwo:transform(12451)
	basinThree:transform(12452)
	basinFour:transform(12453)
end

function revertStorages()
	player:setStorageValue(QS["Storage.Quest.U10_90.FerumbrasAscension.Elements.Active"], 0)
	player:setStorageValue(QS["Storage.Quest.U10_90.FerumbrasAscension.Elements.First"], 0)
	player:setStorageValue(QS["Storage.Quest.U10_90.FerumbrasAscension.Elements.Second"], 0)
	player:setStorageValue(QS["Storage.Quest.U10_90.FerumbrasAscension.Elements.Third"], 0)
	player:setStorageValue(QS["Storage.Quest.U10_90.FerumbrasAscension.Elements.Four"], 0)
	player:setStorageValue(QS["Storage.Quest.U10_90.FerumbrasAscension.Elements.Done"], 0)
end

local redGem = MoveEvent()

function redGem.onStepIn(creature, item, position, fromPosition)
	local player = creature:getPlayer()
	if not player or player:getStorageValue(QS["Storage.Quest.U10_90.FerumbrasAscension.Elements.Active"]) >= 1 then
		position:sendMagicEffect(CONST_ME_TELEPORT)
		return true
	end
	if item.itemid == 9562 then
		local leverFirst = Tile(Position(33651, 32661, 13)):getItemById(10029) or Tile(Position(33651, 32661, 13)):getItemById(10030) -- lever red
		local leverSecond = Tile(Position(33671, 32638, 13)):getItemById(10029) or Tile(Position(33671, 32638, 13)):getItemById(10030) -- lever blue
		local leverThird = Tile(Position(33613, 32691, 13)):getItemById(10029) or Tile(Position(33613, 32691, 13)):getItemById(10030) -- lever green
		local leverFour = Tile(Position(33671, 32688, 13)):getItemById(10029) or Tile(Position(33671, 32688, 13)):getItemById(10030) -- lever green
		player:setStorageValue(QS["Storage.Quest.U10_90.FerumbrasAscension.Elements.First"], 1) -- red
		player:setStorageValue(QS["Storage.Quest.U10_90.FerumbrasAscension.Elements.Second"], 3) -- blue
		player:setStorageValue(QS["Storage.Quest.U10_90.FerumbrasAscension.Elements.Third"], 2) -- green
		player:setStorageValue(QS["Storage.Quest.U10_90.FerumbrasAscension.Elements.Four"], 4) -- blood
		player:sendTextMessage(
			MESSAGE_EVENT_ADVANCE,
			"You hear a whisper: \z
		'You will not be guided but your path shines in the colours red, blue and green. Heed this hierarchy.'"
		)
		if not leverFirst or not leverSecond or not leverThird or not leverFour then
			return false
		end
		leverFirst:setActionId(53820 + player:getStorageValue(QS["Storage.Quest.U10_90.FerumbrasAscension.Elements.First"]))
		leverSecond:setActionId(53820 + player:getStorageValue(QS["Storage.Quest.U10_90.FerumbrasAscension.Elements.Second"]))
		leverThird:setActionId(53820 + player:getStorageValue(QS["Storage.Quest.U10_90.FerumbrasAscension.Elements.Third"]))
		leverFour:setActionId(53824)
	end
	player:setStorageValue(QS["Storage.Quest.U10_90.FerumbrasAscension.Elements.Active"], 1)
	item:transform(9564)
	addEvent(activeBasin, 1 * 1000, position)
	addEvent(revertBasin, 60 * 60 * 1000, position)
	addEvent(revertStorages, 60 * 60 * 1000)
	addEvent(revertItem, 60 * 60 * 1000, position, 8648, item.itemid)
	return true
end

redGem:type("stepin")
QC.aid_M(redGem, 53812)
redGem:register()
