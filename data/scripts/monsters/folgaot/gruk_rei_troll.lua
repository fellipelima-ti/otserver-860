-- FolgaOt: boss da quest "O Rei dos Trolls" (Trekolt). Quest em data/scripts/helblazer/quests_cidades.lua
local mType = Game.createMonsterType("Gruk o Rei Troll")
local monster = {}
monster.description = "Gruk, o Rei Troll"
monster.experience = 1500
monster.outfit = {lookType = 281, lookHead = 0, lookBody = 0, lookLegs = 0, lookFeet = 0, lookAddons = 0}

monster.health = 2200
monster.maxHealth = monster.health
monster.race = "blood"
monster.corpse = 7926
monster.speed = 230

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
	{text = "GRUK ESMAGA!", yell = true},
	{text = "Trekolt ser terra de troll!", yell = false},
}

monster.loot = {
	{id = "gold coin", chance = 100000, maxCount = 100},
	{id = "platinum coin", chance = 80000, maxCount = 10},
	{id = "health potion", chance = 60000, maxCount = 10},
	{id = "troll green", chance = 50000, maxCount = 3},
	{id = "battle shield", chance = 20000},
	{id = "spike sword", chance = 8000},
	{id = "dwarven shield", chance = 15000},
}

monster.attacks = {
	{name = "melee", interval = 2000, attack = 55, skill = 60, effect = CONST_ME_DRAWBLOOD},
	{name = "combat", interval = 2000, chance = 18, minDamage = -40, maxDamage = -110, range = 7, target = true, type = COMBAT_PHYSICALDAMAGE, shootEffect = CONST_ANI_LARGEROCK},
	{name = "combat", interval = 3000, chance = 12, minDamage = -50, maxDamage = -120, radius = 2, target = false, type = COMBAT_PHYSICALDAMAGE, effect = CONST_ME_GROUNDSHAKER},
}

monster.defenses = {
	defense = 25,
	armor = 25,
	{name = "combat", interval = 3000, chance = 12, type = COMBAT_HEALING, minDamage = 80, maxDamage = 180, effect = CONST_ME_MAGIC_BLUE},
}

monster.elements = {
	{type = COMBAT_EARTHDAMAGE, percent = 10},
	{type = COMBAT_FIREDAMAGE, percent = -10},
}

monster.immunities = {
	{type = "paralyze", condition = true},
	{type = "invisible", condition = true},
}

mType:register(monster)
