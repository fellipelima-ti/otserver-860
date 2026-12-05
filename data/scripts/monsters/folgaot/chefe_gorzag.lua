-- FolgaOt: boss da quest "A Horda de Varak" (Varak). Quest em data/scripts/helblazer/quests_cidades.lua
local mType = Game.createMonsterType("Chefe Gorzag")
local monster = {}
monster.description = "o Chefe Gorzag"
monster.experience = 5000
monster.outfit = {lookType = 2, lookHead = 0, lookBody = 0, lookLegs = 0, lookFeet = 0, lookAddons = 0}

monster.health = 6500
monster.maxHealth = monster.health
monster.race = "blood"
monster.corpse = 6008
monster.speed = 260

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
	{text = "A horda nunca cai!", yell = true},
	{text = "Varak sera nossa!", yell = false},
	{text = "Gorzag vai quebrar voces!", yell = false},
}

monster.loot = {
	{id = "platinum coin", chance = 100000, maxCount = 30},
	{id = "strong health potion", chance = 70000, maxCount = 10},
	{id = "strong mana potion", chance = 70000, maxCount = 10},
	{id = "orcish axe", chance = 40000},
	{id = "dragon hammer", chance = 15000},
	{id = "warrior helmet", chance = 12000},
	{id = "knight armor", chance = 10000},
	{id = "fire axe", chance = 4000},
}

monster.attacks = {
	{name = "melee", interval = 2000, attack = 80, skill = 75, effect = CONST_ME_DRAWBLOOD},
	{name = "combat", interval = 2000, chance = 18, minDamage = -80, maxDamage = -200, range = 7, target = true, type = COMBAT_PHYSICALDAMAGE, shootEffect = CONST_ANI_THROWINGSTAR},
	{name = "combat", interval = 3000, chance = 12, minDamage = -100, maxDamage = -220, radius = 3, target = false, type = COMBAT_PHYSICALDAMAGE, effect = CONST_ME_GROUNDSHAKER},
}

monster.defenses = {
	defense = 35,
	armor = 35,
	{name = "combat", interval = 3000, chance = 10, type = COMBAT_HEALING, minDamage = 150, maxDamage = 350, effect = CONST_ME_MAGIC_BLUE},
	{name = "speed", interval = 4000, chance = 10, speed = 300, effect = CONST_ME_MAGIC_RED, duration = 5000},
}

monster.elements = {
	{type = COMBAT_PHYSICALDAMAGE, percent = 10},
	{type = COMBAT_EARTHDAMAGE, percent = 20},
	{type = COMBAT_DEATHDAMAGE, percent = -10},
}

monster.immunities = {
	{type = "paralyze", condition = true},
	{type = "invisible", condition = true},
}

mType:register(monster)
