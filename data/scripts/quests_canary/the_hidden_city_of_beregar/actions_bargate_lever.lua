-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local config = {
	{ gatePosX = Position(32569, 31421, 9), gatePosY = Position(32569, 31422, 9), tileIdX = 501, tileIdY = 502 },
	{ gatePosX = Position(32600, 31421, 9), gatePosY = Position(32600, 31422, 9), tileIdX = 502, tileIdY = 501 },
}

local function wall(i)
	if Tile(config[i].gatePosX):getItemById(3524) then
		Tile(config[i].gatePosX):getItemById(3524):remove(1613)
		Tile(config[i].gatePosX):getItemById(3519):remove(1608)
		Tile(config[i].gatePosY):getItemById(3524):remove(1613)
		Tile(config[i].gatePosY):getItemById(3519):remove(1608)
	else
		Game.createItem(3524, 1, config[i].gatePosX)
		Game.createItem(3519, 1, config[i].gatePosX)
		Game.createItem(3524, 1, config[i].gatePosY)
		Game.createItem(3519, 1, config[i].gatePosY)
	end
end

local theHiddenBeregar = Action()
function theHiddenBeregar.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	if table.contains({ 52568, 52570 }, item:getPosition().x) and player:getPosition().x ~= 32569 then
		wall(1)
	elseif table.contains({ 52599, 52601 }, item:getPosition().x) and player:getPosition().x ~= 32600 then
		wall(2)
	end
	return item:transform(item.itemid == 1945 and 1946 or 1945)
end

QC.aid_A(theHiddenBeregar, 30005)
theHiddenBeregar:register()
