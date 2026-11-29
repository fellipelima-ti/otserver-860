-- FolgaOt: boss de Liberty Bay (cidade VIP). Sala e recompensa em data/scripts/helblazer/bosses.lua
local mType = Game.createMonsterType("Capitao Mare Negra")
local monster = {}
monster.description = "o Capitao Mare Negra"
monster.experience = 35000
monster.outfit = {lookType = 151, lookHead = 0, lookBody = 87, lookLegs = 0, lookFeet = 0, lookAddons = 3}

monster.health = 70000
monster.maxHealth = monster.health
monster.race = "blood"
monster.corpse = 6080
monster.speed = 400

monster.changeTarget = {interval = 4 * 1000, chance = 25}

monster.flags = {
	summonable = false,
	attackable = true,
	hostile = true,
	illusionable = false,
	convinceable = false,
	pushable = false,
	canpushitems = true,
	canpushcreatures = true,
	targetDistance = 1,
	staticAttackChance = 80,
	isboss = true
}

monster.light = {level = 4, color = 35}

monster.voices = {
	interval = 4000,
	chance = 15,
	{text = "O MAR NEGRO VAI ENGOLIR VOCES!", yell = true},
	{text = "Mais um para a minha tripulacao de afogados!", yell = false},
	{text = "Arrr! Esse tesouro e meu!", yell = false},
}

monster.maxSummons = 3
monster.summons = {
	{name = "Smuggler", chance = 12, interval = 2000},
}

monster.loot = {
	{id = "crystal coin", chance = 100000, maxCount = 12},
	{id = "great health potion", chance = 80000, maxCount = 20},
	{id = "great spirit potion", chance = 70000, maxCount = 20},
	{id = "small sapphire", chance = 60000, maxCount = 10},
	{id = "boots of haste", chance = 12000},
	{id = "royal crossbow", chance = 10000},
	{id = "wand of inferno", chance = 10000},
	{id = "hailstorm rod", chance = 10000},
	{id = "spellbook of mind control", chance = 8000},
}

monster.attacks = {
	{name = "melee", interval = 2000, attack = 200, skill = 120, effect = CONST_ME_DRAWBLOOD},
	-- onda do mar em linha
	{name = "combat", interval = 2000, chance = 15, minDamage = -280, maxDamage = -600, length = 8, spread = 3, type = COMBAT_ICEDAMAGE, effect = CONST_ME_LOSEENERGY},
	-- tiro de canhao a distancia
	{name = "combat", interval = 2000, chance = 14, minDamage = -250, maxDamage = -500, range = 7, radius = 2, target = true, type = COMBAT_PHYSICALDAMAGE, shootEffect = CONST_ANI_LARGEROCK, effect = CONST_ME_EXPLOSIONAREA},
	-- redemoinho em volta
	{name = "combat", interval = 3000, chance = 10, minDamage = -150, maxDamage = -400, radius = 4, target = false, type = COMBAT_ICEDAMAGE, effect = CONST_ME_ICETORNADO},
}

monster.defenses = {
	defense = 60,
	armor = 60,
	{name = "combat", interval = 3000, chance = 12, type = COMBAT_HEALING, minDamage = 500, maxDamage = 1100, effect = CONST_ME_MAGIC_BLUE},
	{name = "speed", interval = 3000, chance = 12, speed = 450, effect = CONST_ME_MAGIC_GREEN, duration = 5000},
}

monster.elements = {
	{type = COMBAT_ICEDAMAGE, percent = 80},
	{type = COMBAT_PHYSICALDAMAGE, percent = 10},
	{type = COMBAT_ENERGYDAMAGE, percent = -20},
	{type = COMBAT_EARTHDAMAGE, percent = -10},
}

monster.immunities = {
	{type = "ice", condition = true},
	{type = "paralyze", condition = true},
	{type = "invisible", condition = true},
}

mType:register(monster)
