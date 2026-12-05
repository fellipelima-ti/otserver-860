-- FolgaOt: boss da quest "O Ninho de Saund" (Saund). Quest em data/scripts/helblazer/quests_cidades.lua
local mType = Game.createMonsterType("Vermithrax")
local monster = {}
monster.description = "Vermithrax, a Matriarca"
monster.experience = 14000
monster.outfit = {lookType = 39, lookHead = 0, lookBody = 0, lookLegs = 0, lookFeet = 0, lookAddons = 0}

monster.health = 16000
monster.maxHealth = monster.health
monster.race = "blood"
monster.corpse = 5984
monster.speed = 240

monster.changeTarget = {interval = 5 * 1000, chance = 15}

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
	staticAttackChance = 90,
	isboss = true
}

monster.voices = {
	interval = 4000,
	chance = 15,
	{text = "ZCHHHHH!", yell = true},
	{text = "Quem ousa tocar no meu ninho?", yell = true},
}

monster.loot = {
	{id = "crystal coin", chance = 100000, maxCount = 3},
	{id = "platinum coin", chance = 100000, maxCount = 50},
	{id = "great health potion", chance = 70000, maxCount = 15},
	{id = "great mana potion", chance = 70000, maxCount = 15},
	{id = "red dragon scale", chance = 50000, maxCount = 3},
	{id = "red dragon leather", chance = 40000, maxCount = 2},
	{id = "dragon scale mail", chance = 15000},
	{id = "royal helmet", chance = 12000},
	{id = "fire sword", chance = 15000},
	{id = "golden armor", chance = 5000},
}

monster.attacks = {
	{name = "melee", interval = 2000, attack = 110, skill = 80, effect = CONST_ME_DRAWBLOOD},
	{name = "combat", interval = 2000, chance = 15, minDamage = -250, maxDamage = -500, length = 8, spread = 3, type = COMBAT_FIREDAMAGE, effect = CONST_ME_FIREAREA},
	{name = "combat", interval = 2000, chance = 12, minDamage = -150, maxDamage = -330, range = 7, radius = 4, target = true, type = COMBAT_FIREDAMAGE, shootEffect = CONST_ANI_FIRE, effect = CONST_ME_FIREAREA},
	{name = "combat", interval = 3000, chance = 10, minDamage = -200, maxDamage = -400, radius = 3, target = false, type = COMBAT_PHYSICALDAMAGE, effect = CONST_ME_EXPLOSIONAREA},
}

monster.defenses = {
	defense = 50,
	armor = 50,
	{name = "combat", interval = 3000, chance = 12, type = COMBAT_HEALING, minDamage = 300, maxDamage = 700, effect = CONST_ME_MAGIC_BLUE},
}

monster.elements = {
	{type = COMBAT_FIREDAMAGE, percent = 100},
	{type = COMBAT_EARTHDAMAGE, percent = 50},
	{type = COMBAT_ICEDAMAGE, percent = -10},
	{type = COMBAT_ENERGYDAMAGE, percent = 20},
}

monster.immunities = {
	{type = "paralyze", condition = true},
	{type = "invisible", condition = true},
}

mType:register(monster)
