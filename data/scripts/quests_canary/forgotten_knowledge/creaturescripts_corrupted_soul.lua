-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local function removeVortex(pos)
	local vortex = Tile(pos):getItemById(43726) or Tile(pos):getItemById(43727) or Tile(pos):getItemById(43728)
	if vortex then
		vortex:remove()
	end
end

local corruptedSoul = CreatureEvent("CorruptedSoul")
function corruptedSoul.onDeath(creature, corpse, lasthitkiller, mostdamagekiller, lasthitunjustified, mostdamageunjustified)
	local targetMonster = creature:getMonster()
	if not targetMonster then
		return true
	end
	local pos = targetMonster:getPosition()
	local vortex = Tile(pos):getItemById(43726) or Tile(pos):getItemById(43727) or Tile(pos):getItemById(43728)
	if not vortex then
		Game.createItem(43726, 1, pos)
		return true
	end
	if vortex:getId() == 23726 then
		vortex:transform(43727)
	elseif vortex:getId() == 23727 then
		vortex:transform(43728)
	end
	addEvent(removeVortex, 30 * 1000, pos)
	return true
end

corruptedSoul:register()
