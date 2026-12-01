-- FolgaOt: Freakish Lost Soul (Hunt 1 - Cave das Almas, level 300+). Aparencia 1268 pintada de vermelho.
local mType = Game.createMonsterType("Freakish Lost Soul")
local monster = {}
monster.description = "a freakish lost soul"
monster.experience = 7020
monster.outfit = {lookType = 1268, lookHead = 94, lookBody = 94, lookLegs = 94, lookFeet = 94}

monster.health = 7000
monster.maxHealth = monster.health
monster.race = "undead"
monster.corpse = 5993
monster.speed = 260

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
	{text = "Nao, nao, nao!!", yell = false},
	{text = "Uii uii uiii!", yell = false},
}

monster.loot = {
	{id = "platinum coin", chance = 60000, maxCount = 3},
	{id = "soul orb", chance = 30000},
	{id = "small sapphire", chance = 5000, maxCount = 2},
	{id = "emerald bangle", chance = 3000},
	{id = "energy ring", chance = 1500},
	{id = "royal crossbow", chance = 500},
}

monster.attacks = {
	{name = "melee", interval = 2000, attack = 80, skill = 150, effect = CONST_ME_DRAWBLOOD},
	{name = "combat", interval = 2000, chance = 15, minDamage = 0, maxDamage = -400, range = 7, target = true, type = COMBAT_PHYSICALDAMAGE, shootEffect = CONST_ANI_POWERBOLT, effect = CONST_ME_DRAWBLOOD},
	{name = "combat", interval = 2000, chance = 12, minDamage = -500, maxDamage = -600, radius = 1, target = false, type = COMBAT_DEATHDAMAGE, effect = CONST_ME_MORTAREA},
	{name = "combat", interval = 2000, chance = 12, minDamage = -400, maxDamage = -620, length = 7, spread = 0, type = COMBAT_ENERGYDAMAGE, effect = CONST_ME_ENERGYAREA},
	{name = "combat", interval = 2000, chance = 10, minDamage = -450, maxDamage = -800, range = 7, target = true, type = COMBAT_LIFEDRAIN, effect = CONST_ME_MAGIC_RED},
	{name = "combat", interval = 2000, chance = 10, minDamage = -240, maxDamage = -300, range = 7, target = true, type = COMBAT_MANADRAIN, shootEffect = CONST_ANI_ONYXARROW, effect = CONST_ME_MAGIC_BLUE},
}

monster.defenses = {
	defense = 45,
	armor = 85,
}

-- dano recebido: positivo = resiste, negativo = toma mais
monster.elements = {
	{type = COMBAT_PHYSICALDAMAGE, percent = 60},
	{type = COMBAT_EARTHDAMAGE, percent = 70},
	{type = COMBAT_ENERGYDAMAGE, percent = 35},
	{type = COMBAT_HOLYDAMAGE, percent = -40},
}

monster.immunities = {
	{type = "death", combat = true},
	{type = "lifedrain", combat = true},
	{type = "paralyze", condition = true},
	{type = "invisible", condition = true},
}

mType:register(monster)
