-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local bosses = {
	["the count of the core"] = { teleportPosition = Position(33681, 32340, 15), toPosition = Position(33682, 32315, 15), toPositionBack = Position(33324, 32111, 15) },
	["the duke of the depths"] = { teleportPosition = Position(33719, 32302, 15), toPosition = Position(33691, 32301, 15), toPositionBack = Position(33275, 32318, 15) },
	["the baron from below"] = { teleportPosition = Position(33650, 32312, 15), toPosition = Position(33668, 32301, 15), toPositionBack = Position(33462, 32267, 15) },
}

local function revert(position, toPosition)
	-- FolgaOt: troca removendo e criando (transform entre esses dois portais apagava o item aqui)
	local teleport = Tile(position):getItemById(42761)
	if teleport then
		teleport:remove()
		local novo = Game.createItem(1387, 1, position)
		if novo then
			novo:setDestination(toPosition)
		end
	end
end

local bossesMissionDepth = CreatureEvent("DepthWarzoneBossDeath")
function bossesMissionDepth.onDeath(creature)
	local boss = bosses[creature:getName():lower()]
	if not boss then
		return true
	end

	local teleport = Tile(boss.teleportPosition):getItemById(1387)
	if teleport then
		teleport:remove()
		teleport = Game.createItem(42761, 1, boss.teleportPosition)
		if teleport then
			teleport:setDestination(boss.toPosition)
		end
		addEvent(revert, 20 * 60 * 1000, boss.teleportPosition, boss.toPositionBack)
	end
	return true
end

bossesMissionDepth:register()
