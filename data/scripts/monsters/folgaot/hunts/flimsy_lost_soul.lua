-- FolgaOt: Flimsy Lost Soul (Hunt 1 - Cave das Almas, level 300+). Aparencia 1268 pintada de verde.
local mType = Game.createMonsterType("Flimsy Lost Soul")
local monster = {}
monster.description = "a flimsy lost soul"
monster.experience = 4500
monster.outfit = {lookType = 1268, lookHead = 82, lookBody = 82, lookLegs = 82, lookFeet = 82}

monster.health = 4000
monster.maxHealth = monster.health
monster.race = "undead"
monster.corpse = 5993
monster.speed = 240

monster.changeTarget = {interval = 4000, chance = 10}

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
}

monster.voices = {
	interval = 5000,
	chance = 10,
	{text = "Socorro! Socorro!", yell = false},
	{text = "Uuu uuu!", yell = false},
}

monster.loot = {
	{id = "platinum coin", chance = 60000, maxCount = 2},
	{id = "soul orb", chance = 30000},
	{id = "wand of cosmic energy", chance = 6000},
	{id = "terra rod", chance = 2500},
	{id = "hailstorm rod", chance = 2500},
	{id = "wand of starstorm", chance = 2500},
	{id = "wand of voodoo", chance = 500},
	{id = "stone skin amulet", chance = 500},
}

monster.attacks = {
	{name = "melee", interval = 2000, attack = 60, skill = 120, effect = CONST_ME_DRAWBLOOD},
	{name = "combat", interval = 2000, chance = 15, minDamage = 0, maxDamage = -450, range = 7, target = true, type = COMBAT_PHYSICALDAMAGE, shootEffect = CONST_ANI_POWERBOLT, effect = CONST_ME_DRAWBLOOD},
	{name = "combat", interval = 2000, chance = 12, minDamage = -360, maxDamage = -500, radius = 1, target = false, type = COMBAT_DEATHDAMAGE, effect = CONST_ME_MORTAREA},
	{name = "combat", interval = 2000, chance = 12, minDamage = -300, maxDamage = -420, length = 7, spread = 0, type = COMBAT_ENERGYDAMAGE, effect = CONST_ME_ENERGYAREA},
	{name = "combat", interval = 2000, chance = 10, minDamage = -320, maxDamage = -400, range = 7, target = true, type = COMBAT_LIFEDRAIN, effect = CONST_ME_MAGIC_RED},
	{name = "combat", interval = 2000, chance = 10, minDamage = -105, maxDamage = -210, range = 7, target = true, type = COMBAT_MANADRAIN, shootEffect = CONST_ANI_ONYXARROW, effect = CONST_ME_MAGIC_BLUE},
}

monster.defenses = {
	defense = 40,
	armor = 79,
}

-- dano recebido: positivo = resiste, negativo = toma mais
monster.elements = {
	{type = COMBAT_PHYSICALDAMAGE, percent = 50},
	{type = COMBAT_EARTHDAMAGE, percent = 20},
	{type = COMBAT_ENERGYDAMAGE, percent = 20},
	{type = COMBAT_HOLYDAMAGE, percent = -20},
}

monster.immunities = {
	{type = "death", combat = true},
	{type = "lifedrain", combat = true},
	{type = "paralyze", condition = true},
	{type = "invisible", condition = true},
}

mType:register(monster)
