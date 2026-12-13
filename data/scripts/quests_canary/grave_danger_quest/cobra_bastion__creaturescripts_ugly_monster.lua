-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local randLoot = {
	{ itemId = 2666 },
	{ itemId = 2671 },
	{ itemId = 7909 },
	{ itemId = 2676 },
	{ itemId = 2680 },
	{ itemId = 2682 },
	{ itemId = 2675 },
	{ itemId = 2690 },
	{ itemId = 50059 },
	{ itemId = 50060 },
	{ itemId = 50061 },
}

local uglyMonster = nil
local removeEvent = nil
local creatureToSpawn = {}

local uglyMonsterSpawn = CreatureEvent("UglyMonsterSpawn")
function uglyMonsterSpawn.onHealthChange(creature, attacker, primaryDamage, primaryType, secondaryDamage, secondaryType, origin)
	primaryDamage, secondaryDamage = math.abs(primaryDamage), math.abs(secondaryDamage) -- FolgaOt: no Canary o dano chega positivo
	if not creature then
		return primaryDamage, primaryType, secondaryDamage, secondaryType
	end
	if creatureToSpawn[creature:getId()] then
		return primaryDamage, primaryType, secondaryDamage, secondaryType
	end
	local chance = math.random(1, 1000000)
	if chance < (primaryDamage + secondaryDamage) and QC.gsv(QS["GlobalStorage.UglyMonster"]) ~= 1 then
		uglyMonster = Game.createMonster("Ugly Monster", creature:getPosition())
		creatureToSpawn[creature:getId()] = true
		removeEvent = addEvent(function()
			if uglyMonster then
				uglyMonster:remove()
				Game.setStorageValue(QS["GlobalStorage.UglyMonster"], 0)
			end
		end, 60 * 1000)
		Game.setStorageValue(QS["GlobalStorage.UglyMonster"], 1)
	end
	return primaryDamage, primaryType, secondaryDamage, secondaryType
end

uglyMonsterSpawn:register()

local uglyMonsterCleanup = CreatureEvent("UglyMonsterCleanup")
function uglyMonsterCleanup.onDeath(creature, corpse, killer, mostDamage, unjustified, mostDamage_unjustified)
	if not creature then
		return true
	end
	if not creatureToSpawn[creature:getId()] then
		return true
	end
	table.remove(creatureToSpawn, creature:getId())
	return true
end

uglyMonsterCleanup:register()

local uglyMonsterDeath = CreatureEvent("UglyMonsterDeath")
function uglyMonsterDeath.onDeath(creature, corpse, killer, mostDamage, unjustified, mostDamage_unjustified)
	if removeEvent then
		stopEvent(removeEvent)
	end
	Game.setStorageValue(QS["GlobalStorage.UglyMonster"], 0)
end

uglyMonsterDeath:register()

local uglyMonsterDrop = CreatureEvent("UglyMonsterDrop")
function uglyMonsterDrop.onHealthChange(creature, attacker, primaryDamage, primaryType, secondaryDamage, secondaryType, origin)
	primaryDamage, secondaryDamage = math.abs(primaryDamage), math.abs(secondaryDamage) -- FolgaOt: no Canary o dano chega positivo
	local chance = math.random(100)
	if chance == 100 then
		chance = math.random(100)
		if chance >= 98 then
			chance = math.random(9, 11)
			Game.createItem(randLoot[chance].itemId, 1, creature:getPosition())
		else
			chance = math.random(8)
			Game.createItem(randLoot[chance].itemId, 1, creature:getPosition())
		end
	end
	return primaryDamage, primaryType, secondaryDamage, secondaryType
end

uglyMonsterDrop:register()
