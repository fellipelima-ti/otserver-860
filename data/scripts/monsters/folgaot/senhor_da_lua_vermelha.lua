-- FolgaOt: boss da Noite da Lua Vermelha (aparece so durante o evento; ver data/scripts/helblazer/lua_vermelha.lua)
local mType = Game.createMonsterType("Senhor da Lua Vermelha")
local monster = {}
monster.description = "o Senhor da Lua Vermelha"
monster.experience = 30000
monster.outfit = {lookType = 12, lookHead = 94, lookBody = 94, lookLegs = 94, lookFeet = 0}

monster.health = 60000
monster.maxHealth = monster.health
monster.race = "fire"
monster.corpse = 6068
monster.speed = 400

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
	staticAttackChance = 85,
	isboss = true
}

monster.light = {level = 6, color = 180}

monster.voices = {
	interval = 4000,
	chance = 15,
	{text = "A LUA VERMELHA ME DA FORCA!", yell = true},
	{text = "Seu sangue vai pintar a lua!", yell = false},
	{text = "Ninguem sobrevive a minha noite!", yell = false},
}

monster.loot = {
	{id = "crystal coin", chance = 100000, maxCount = 20},
	{id = "gold ingot", chance = 60000, maxCount = 3},
	{id = "great mana potion", chance = 80000, maxCount = 25},
	{id = "great health potion", chance = 80000, maxCount = 25},
	{id = "red gem", chance = 50000, maxCount = 3},
	{id = "demon helmet", chance = 12000},
	{id = "magic plate armor", chance = 10000},
	{id = "golden legs", chance = 12000},
	{id = "mastermind shield", chance = 10000},
	{id = "boots of haste", chance = 15000},
	{id = "fire axe", chance = 15000},
	{id = "magic sword", chance = 12000},
	{id = "royal crossbow", chance = 12000},
	{id = "wand of inferno", chance = 15000},
	{id = "hailstorm rod", chance = 15000},
	{id = "spellbook of mind control", chance = 10000},
}

monster.attacks = {
	{name = "melee", interval = 2000, attack = 220, skill = 120, effect = CONST_ME_DRAWBLOOD},
	{name = "combat", interval = 2000, chance = 15, minDamage = -300, maxDamage = -700, length = 8, spread = 3, type = COMBAT_FIREDAMAGE, effect = CONST_ME_FIREAREA},
	{name = "combat", interval = 2000, chance = 10, minDamage = -250, maxDamage = -600, radius = 5, target = false, type = COMBAT_DEATHDAMAGE, effect = CONST_ME_MORTAREA},
	{name = "combat", interval = 2000, chance = 12, minDamage = -200, maxDamage = -450, range = 7, target = true, type = COMBAT_FIREDAMAGE, shootEffect = CONST_ANI_FIRE, effect = CONST_ME_FIREAREA},
	{name = "combat", interval = 3000, chance = 8, minDamage = -100, maxDamage = -300, radius = 6, target = false, type = COMBAT_LIFEDRAIN, effect = CONST_ME_MAGIC_RED},
}

monster.defenses = {
	defense = 60,
	armor = 60,
	{name = "combat", interval = 3000, chance = 15, type = COMBAT_HEALING, minDamage = 500, maxDamage = 1200, effect = CONST_ME_MAGIC_RED},
	{name = "speed", interval = 4000, chance = 10, speed = 400, effect = CONST_ME_MAGIC_RED, duration = 5000},
}

monster.elements = {
	{type = COMBAT_FIREDAMAGE, percent = 100},
	{type = COMBAT_DEATHDAMAGE, percent = 50},
	{type = COMBAT_ICEDAMAGE, percent = -15},
	{type = COMBAT_HOLYDAMAGE, percent = -10},
}

monster.immunities = {
	{type = "fire", combat = true, condition = true},
	{type = "paralyze", condition = true},
	{type = "invisible", condition = true},
}

mType:register(monster)
