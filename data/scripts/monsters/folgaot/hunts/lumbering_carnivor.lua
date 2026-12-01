-- FolgaOt: Lumbering Carnivor (Hunt 6 - Vem ser Feliz, level 200+). Aparencia 1133 em verde-azulado escuro.
local mType = Game.createMonsterType("Lumbering Carnivor")
local monster = {}
monster.description = "a lumbering carnivor"
monster.experience = 1452
monster.outfit = {lookType = 1133, lookHead = 104, lookBody = 123, lookLegs = 104, lookFeet = 123}

monster.health = 2600
monster.maxHealth = monster.health
monster.race = "blood"
monster.corpse = 6080
monster.speed = 200

monster.changeTarget = {interval = 4000, chance = 10}

monster.flags = {
	summonable = false, attackable = true, hostile = true, illusionable = false,
	convinceable = false, pushable = false, canpushitems = true, canpushcreatures = true,
	targetDistance = 1, staticAttackChance = 90,
}

monster.loot = {
	{id = "platinum coin", chance = 100000, maxCount = 3},
	{id = "axe", chance = 15000},
	{id = "ice rapier", chance = 12000},
	{id = "sword", chance = 15000},
	{id = "giant shimmering pearl", chance = 3000},
	{id = "glorious axe", chance = 3000},
	{id = "green gem", chance = 3000},
	{id = "two handed sword", chance = 3000},
	{id = "violet gem", chance = 3000},
	{id = "blue gem", chance = 1000},
	{id = "blue robe", chance = 1000},
	{id = "focus cape", chance = 300},
}

monster.attacks = {
	{name = "melee", interval = 2000, attack = 50, skill = 80, effect = CONST_ME_DRAWBLOOD},
	-- crystalline arrow (no 8.60: shiver arrow)
	{name = "combat", interval = 2000, chance = 14, minDamage = 0, maxDamage = -200, range = 7, target = true, type = COMBAT_PHYSICALDAMAGE, shootEffect = CONST_ANI_SHIVERARROW, effect = CONST_ME_DRAWBLOOD},
	-- tiny white / short white: estilhacos de vidro
	{name = "combat", interval = 2000, chance = 12, minDamage = -180, maxDamage = -210, radius = 1, target = false, type = COMBAT_PHYSICALDAMAGE, effect = CONST_ME_GROUNDSHAKER},
	{name = "combat", interval = 2000, chance = 12, minDamage = -160, maxDamage = -190, length = 3, spread = 0, type = COMBAT_PHYSICALDAMAGE, effect = CONST_ME_BLOCKHIT},
	-- explosion de terra
	{name = "combat", interval = 2000, chance = 12, minDamage = -190, maxDamage = -240, range = 7, radius = 2, target = true, type = COMBAT_EARTHDAMAGE, shootEffect = CONST_ANI_EARTH, effect = CONST_ME_STONES},
}

monster.defenses = {
	defense = 35,
	armor = 65,
}

-- dano recebido da imagem: fisico 80%, fogo 140%
monster.elements = {
	{type = COMBAT_PHYSICALDAMAGE, percent = 20},
	{type = COMBAT_FIREDAMAGE, percent = -40},
}

monster.immunities = {
	{type = "invisible", condition = true},
}

mType:register(monster)
